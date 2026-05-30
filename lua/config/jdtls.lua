local function get_jdtls()
  -- Get the Mason Registry to gain access to download binaries
  local mason_registry = require("mason-registry")
  -- Find the JDTLS package in the Mason Registry
  local jdtls = mason_registry.get_package("jdtls")
  -- Find the full path to the drectory where Mason has downloaded the JDTLS binaries
  local jdtls_path = jdtls:get_install_path()
  -- Obtain the path to the jar which runs the language server
  local launcher = vim.fn.glob(jdtls_path .. "/plugins/org.eclipse.equinox.launcher_*.jar")

  -- Declare what operating system is used, win/mac
  local SYSTEM = "mac"

  -- Obtain the path to configuration files for your specific operating system
  local config = jdtls_path .. "/config_" .. SYSTEM

  -- Obtain the path to the Lomboc jar
  local lombok = jdtls_path .. "/lombok.jar"

  return launcher, config, lombok

end

local function get_bundles()
  -- Get the Mason Registry to gain access to downloaded binaries
  local mason_registry = require("mason-registry")
  -- Find the Java Debug Adapter package in the Mason Registry
  local java_debug = mason_registry.get_package("java-debug-adapter")
  -- Obtain the full path to the directory where Mason has downloaded the Java Debug Adapter binaries
  local java_debug_path = java_debug:get_install_path()
  local bundles = {
    vim.fn.glob(java_debug_path .. "/extension/server/com.microsoft.java.debug.plugin-*.jar", 1)
  }

  -- Find the Java Test package in the Mason Registry
  local java_test = mason_registry.get_package("java-test")
  
  local java_test_path = java_test:get_install_path()

  -- Obtain the full path to the directory where Mason has downloaded the Java Test binaries
  vim.list_extend(bundles, vim.split(vim.fn.glob(java_test_path .. "/extension/server/*.jar", 1), "\n"))
  
  return bundles
end

local function get_workspace()
  -- Get the home direcotry of your operating system
  -- mac home is /Users/yourname
  local home = os.getenv("HOME")

  local workspace_path = home .. "/Dev/code/workspace/"

  local project_name = vim.fn.fnamemodify(vim.fn.getcwd(), ":p:h:t")

  local workspace_dir = workspace_path .. project_name

  return workspace_dir
end

local function java_keymaps()
  -- Allow yourself to run JdtCompile as a Vim command
  vim.cmd("command! -buffer -nargs=? -complete=custom, v:lua.require'jdtls'._complete_compile JdtCompile lua require('jdtls').compile(<f-args>)")

  -- Allow yourself register to run JdtUpdateConfig as a vim command
  vim.cmd("command! -buffer JdtUpdateConfig lua require('jdtls').update_project_config()")

  --Allow yourself to run JdtBytecode as a vim command
  vim.cmd("command! -buffer JdtBytecode lua require('jdtls').javap()")

  -- Allow yourself to run JdtShell as a Vim command
  vim.cmd("command! -buffer JdtShell lua require('jdtls').jshell()")

  -- Set a vim motion to <Space> + <Shift>J + o to organize imports in normal mode
  vim.keymap.set('n', '<leader>Jo', "<Cmd> lua require('jdtls').organize_imports()<CR>", {desc="[J]ava [O]rganize Imports"})

  -- Set a vim motion to <Space> + <Shift>J + v to extract the code under the cursor to a variable 
  vim.keymap.set('n', '<leader>Jv', "<Cmd> lua require('jdtls').extract_variable()<CR>", {desc="[J]ava Extract [V]ariable"})
  
  -- Set a vim motion to <Space> + <Shift>J + v to extract the code selected in visual mode to a variable 
  vim.keymap.set('v', '<leader>Jv', "<Esc><Cmd> lua require('jdtls').extract_variable(true)<CR>", {desc="[J]ava Extract [V]ariable"})

  -- Set a vim motion to <Space> + <Shift>J + <shift>C to extract the code under the cursor to a static variable
  vim.keymap.set('n', '<leader>JC', "<Cmd> lua require('jdtls').extract_constant()<CR>", {desc="[J]ava Extract [C]onstant"})

  -- Set a vim motion to <Space> + <Shift>J + v to extract the code selected in visual mode to a static variable 
  vim.keymap.set('v', '<leader>JC', "<Esc><Cmd> lua require('jdtls').extract_constant(true)<CR>", {desc="[J]ava Extract [V]ariable"})

  -- Set a vim motion to <Space> + <Shift>J + t to run the test method currently under the cursor 
  vim.keymap.set('n', '<leader>Jt', "<Cmd> lua require('jdtls').test_nearest_method()<CR>", {desc="[J]ava Extract [T]est Method"})

  -- Set a vim motion to <Space> + <Shift>J + t to run the test method currently under the cursor in visual mode
  vim.keymap.set('v', '<leader>Jt', "<Esc><Cmd> lua require('jdtls').test_nearest_method()<CR>", {desc="[J]ava Extract [T]est Method"})

  -- Set a vim motion to <Space> + <Shift>J + <Shit>T to run the test method currently under the cursor 
  vim.keymap.set('n', '<leader>JT', "<Cmd> lua require('jdtls').test_class()<CR>", {desc="[J]ava [T]est Class"})

  -- Set a vim motion to <Space> + <Shift>J + t to run the test method currently under the cursor 
  vim.keymap.set('n', '<leader>Ju', "<Cmd> JdtUpdateConfig<CR>", {desc="[J]ava [U]pdate Config"})

end

local function setup_jdtls()
  local jdtls = require("jdtls")

  -- Get the paths to the jdtls jar, operating specific configuration directory, and lombok jar
  local launcher, os_config, lombok = get_jdtls()

  -- Get the path yo specified to hold project information
  local workspace_dir = get_workspace()

  -- Get the bundels list with the jars to the debu adapter, and testing adapters
  local bundles = get_bundles()

  -- Determine the root dir of the project by looking for these specific markers
  local root_dir = jdtls.setup.find_root({ '.git', 'mvnw', 'gradlew', 'pom.xml', 'build.gradle' })

  -- Tell our JDTLS language features it is capable of 
  local capabilities = {
    workspace = {
      configuration = true
    },
    textDocument = {
      completion = {
        snippetSupport = false
      }
    }
  }

  local lsp_capabilities = require("cmp_nvim_lsp").default_capabilities()

  for k,v in pairs(lsp_capabilities) do capabilities[k] = v end

  -- Get the default extended client capabilities of the JDTLS language server
  local extendedClientCapabilities = jdtls.extendedClientCapabilities
  -- Modify one property called resolveAdditionalTextEditsSupport and set it to true
  extendedClientCapabilities.resolveAdditonalTextEditsSupport = true

  -- Set the command that starts the JDTLS language server jar
  local cmd = {
    'java',
    '-Declipse.application=org.eclipse.jdt.ls.core.id1',
    '-Dosgi.bundles.defaultStartLevel=4',
    '-Declipse.product=org.eclipse.jdt.ls.core.product',
    '-Dlog.protocol=true',
    '-Dlog.level=ALL',
    '-Xmx1g',
    '--add-modules=All-SYSTEM',
    '--add-opens', 'java.base/java.util=ALL-UNNAMED',
    '--add-opens', 'java.base/java.lang=ALL-UNNAMED',
    '-javaagent:' .. lombok,
    '-jar', 
    launcher,
    '-configuration',
    os_config,
    '-data',
    workspace_dir
  }


  -- Configure settings in the JDTLS server
  local settings = {
    java = {
      -- Enable code formating
      format = {
        enabled = true,
        -- Use the Google Style guid for code formatting
        settings = {
          url = vim.fn.stdpath("config") .. "/lang_servers/intellij-java-google-style.xml",
          profile = "GoogleStyle"
        }

      },
      -- Enable downloading archives from eclipse automatically
      eclipse = {
        downloadSources = true
      },
      -- Enable downloading archives from maven automatically
      maven = {
        downloadSources = true
      },
      -- Enable method signature help
      signatureHelp = {
        enabled = true
      },
      -- Use the fernflower decompiler when using the javap command to decompile byte code back to java code
      contentProvider = {
        preferred = "fernflower"
      },
      -- Setup automatic package import organization on file save
      saveActions = {
        organizeImports = true
      },
      -- Customize completion options
      completions = {
        -- When using an unimported static method, how should the LSP rank possible places to import the static method from
        favoriteStaticMembers = {
          "org.hamcrest.MatcherAssert.assertThat",
          "org.hamcrest.Matchars.*",
          "org.hamcrest.coreMatchers.*",
          "org.junit.jupiter.api.Assertions.*",
          "java.util.Objects.requireNonNull",
          "java.util.Objects.requireNonNullElse",
          "org.mockito.Mockito.*",
        },
        -- Try not to suggest imports from these packages in the code action window
        filteredTypes = {
          "com.sun.*",
          "io.micrometer.shaded.*",
          "java.awt.*",
          "jdk.*",
          "sun.*",
        },
        -- Set the order in which the language server shoudl organize imports
        importOrder = {
          "java",
          "jakarta",
          "javax",
          "com",
          "org",

        }
      },
      sources = {
        -- How many classes from a specific package should be imported before automatic imports combine them all into a single import
        organizeImports = {
          starThreshold = 9999,
          staticThreshold = 9999
        }
      },
      -- How should different pieces of code be generated
      codeGeneration = {
        -- When generating toString use a json format
        toString = {
          template = "$(object.className){${member.name()}=${member.value}, ${otherMembers}}"
        },
        -- When generating hashCode and queals methos use the java 7 objects method
        hashCodeEquals = {
          useJava70Objects = true
        },
        -- When generating code use code blocks
        useBlocks = true

      },
      -- if changes to the project will require the developer to update the projects configuration, advise the developer before accepting the change
      configuration = {
        updateBuildConfiguration = "interactive"
      },
      --enable code lens in the lsp
      referencesCodeLens = {
        enabled = true
      },
      -- enable inlay hints for parameter names
      inlayHints = {
        parameterNames = {
          enabled = "all"
        } 
      }
    }
  }


  -- Create a table called init_options to pass the bundles with debug and testing jar, along with the extended client capabilities to the start or attach function of JDTLS  
  local init_options = {
    bundles = bundles,
    extendedClientCapabilities = extendedClientCapabilities
  }

  -- Function that will be ran once the language server is attached
  local on_attach = function(_, bufnr)
    -- Map the Java specific key mappings once the server is attached
    java_keymaps()

    -- setup the java debug adapter of the JDTLS server
    require('jdtls.dap').setup_dap()
    
    -- there ClassDefNotFoundException occurs when debugging, try to run the debug tool while int eh main class of the application or restart the neovim instance
    require('jdtls.dap').setup_dap_main_class_configs()
    
    require('jdtls_setup').add_commands()

    -- Refresh the codeLens
    -- -- Code lens enables features such as code reference counts, implementation counts, and more.
    vim.lsp.codelens.refresh()

    -- Setup a function taht automatically runs every time a java file is saved to refresh the code lens
    vim.api.nvim_create_autocmd("BufWritePost", {

      pattern = {"*.java"},
      callback = function()
        local _, _ = pcall(vim.lsp.codelens.refresh)
      end
    })
  end

  -- Create the configuration table for the start or attach function
  local config = {
    cmd = cmd,
    root_dir = root_dir,
    settings = settings,
    capabilities = capabilities,
    init_options = init_options,
    on_attach = on_attach
  }


  -- Start the JDTLS server
  require('jdtls').start_or_attach(config)

end

return {
  setup_jdtls = setup_jdtls,
}

