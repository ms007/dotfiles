return {
  -- Mason installs jdtls, but nvim-jdtls below starts it (no duplicate server)
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = { jdtls = {} },
      setup = {
        jdtls = function()
          return true
        end,
      },
    },
  },
  { "mason-org/mason.nvim", opts = { ensure_installed = { "java-debug-adapter", "java-test" } } },
  { "nvim-treesitter/nvim-treesitter", opts = { ensure_installed = { "java" } } },
  {
    "mfussenegger/nvim-jdtls",
    ft = "java",
    dependencies = {
      "mason-org/mason.nvim",
      "saghen/blink.cmp",
      "mfussenegger/nvim-dap",
    },
    config = function()
      local jdtls = require("jdtls")

      -- Debug-Bundles sammeln (java-debug-adapter + java-test, von Mason installiert)
      local bundles = vim.fn.glob("$MASON/share/java-debug-adapter/com.microsoft.java.debug.plugin-*.jar", false, true)
      vim.list_extend(bundles, vim.fn.glob("$MASON/share/java-test/*.jar", false, true))

      local capabilities = require("blink.cmp").get_lsp_capabilities()

      -- Java project run/restart state
      local java_run_buf = nil

      local function stop_java()
        if java_run_buf and vim.api.nvim_buf_is_valid(java_run_buf) then
          local chan = vim.b[java_run_buf].terminal_job_id
          if chan then
            vim.fn.jobstop(chan)
          end
          vim.api.nvim_buf_delete(java_run_buf, { force = true })
        end
        java_run_buf = nil
      end

      local function detect_run_cmd(root_dir)
        local has_mvnw = vim.fn.filereadable(root_dir .. "/mvnw") == 1
        local has_pom = vim.fn.filereadable(root_dir .. "/pom.xml") == 1
        local has_gradlew = vim.fn.filereadable(root_dir .. "/gradlew") == 1
        local has_gradle = vim.fn.filereadable(root_dir .. "/build.gradle") == 1
          or vim.fn.filereadable(root_dir .. "/build.gradle.kts") == 1

        if has_pom then
          local mvn = has_mvnw and "./mvnw" or "mvn"
          local pom = table.concat(vim.fn.readfile(root_dir .. "/pom.xml"), "\n")
          if pom:find("spring%-boot") then
            return mvn .. " spring-boot:run"
          end
          return mvn .. " compile exec:java"
        elseif has_gradle then
          local gradle = has_gradlew and "./gradlew" or "gradle"
          local build_file = root_dir .. "/build.gradle"
          if vim.fn.filereadable(build_file) == 0 then
            build_file = root_dir .. "/build.gradle.kts"
          end
          local content = table.concat(vim.fn.readfile(build_file), "\n")
          if content:find("spring") then
            return gradle .. " bootRun"
          end
          return gradle .. " run"
        end
        return nil
      end

      local function run_java(root_dir)
        stop_java()
        -- Ensure wrapper scripts are executable
        for _, wrapper in ipairs({ "gradlew", "mvnw" }) do
          local path = root_dir .. "/" .. wrapper
          if vim.fn.filereadable(path) == 1 and not vim.uv.fs_access(path, "X") then
            vim.fn.system({ "chmod", "+x", path })
          end
        end
        local cmd = detect_run_cmd(root_dir)
        if not cmd then
          vim.notify("No Maven/Gradle project found", vim.log.levels.WARN)
          return
        end
        vim.cmd("botright split | resize 15")
        vim.fn.termopen(cmd, { cwd = root_dir })
        java_run_buf = vim.api.nvim_get_current_buf()
        vim.cmd("wincmd p")
        vim.notify("Running: " .. cmd, vim.log.levels.INFO)
      end

      local function start_jdtls()
        if vim.fn.executable("jdtls") == 0 or vim.fn.executable("java") == 0 then
          vim.notify("jdtls or java not found (see :Mason, install a JDK)", vim.log.levels.WARN, { title = "Java" })
          return
        end
        local root = require("jdtls.setup").find_root({ ".git", "mvnw", "gradlew", "pom.xml", "build.gradle" })
        local project_name = root and vim.fn.fnamemodify(root, ":t") or "standalone"
        local workspace_dir = vim.fn.stdpath("data") .. "/jdtls-workspace/" .. project_name

        jdtls.start_or_attach({
          -- Masons jdtls-Wrapper waehlt die passende Plattform-Config (Linux/macOS) selbst
          cmd = {
            vim.fn.exepath("jdtls"),
            "--jvm-arg=-Xmx1g",
            "-data",
            workspace_dir,
          },
          root_dir = root or vim.fn.getcwd(),
          capabilities = capabilities,
          init_options = {
            bundles = bundles,
          },
          settings = {
            java = {
              format = {
                settings = {
                  profile = {
                    tabSize = 4,
                    indentationSize = 4,
                  },
                },
              },
              signatureHelp = { enabled = true },
              completion = {
                favoriteStaticMembers = {
                  "org.junit.Assert.*",
                  "org.junit.Assume.*",
                  "org.junit.jupiter.api.Assertions.*",
                  "org.mockito.Mockito.*",
                  "org.mockito.ArgumentMatchers.*",
                },
              },
              sources = {
                organizeImports = {
                  starThreshold = 9999,
                  staticStarThreshold = 9999,
                },
              },
            },
          },
          on_attach = function(_, bufnr)
            local map = function(keys, func, desc)
              vim.keymap.set("n", keys, func, { buffer = bufnr, desc = "Java: " .. desc })
            end
            map("<leader>jo", jdtls.organize_imports, "[O]rganize Imports")
            map("<leader>jv", jdtls.extract_variable, "Extract [V]ariable")
            map("<leader>jc", jdtls.extract_constant, "Extract [C]onstant")
            vim.keymap.set("v", "<leader>jm", function()
              jdtls.extract_method(true)
            end, { buffer = bufnr, desc = "Java: Extract [M]ethod" })

            -- Run / Stop
            map("<leader>jr", function()
              run_java(root or vim.fn.getcwd())
            end, "[R]un / Restart Project")
            map("<leader>jS", stop_java, "[S]top Project")

            -- DAP nach LSP-Init registrieren
            jdtls.setup_dap({ hotcodereplace = "auto" })
            require("jdtls.dap").setup_dap_main_class_configs()
            map("<leader>jt", require("jdtls").test_nearest_method, "[T]est Nearest Method")
            map("<leader>jT", require("jdtls").test_class, "[T]est Class")
          end,
        })
      end

      vim.api.nvim_create_autocmd("FileType", {
        pattern = "java",
        callback = start_jdtls,
      })

      start_jdtls()
    end,
  },
}
