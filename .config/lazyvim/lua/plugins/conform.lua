local util = require("conform.util")

-- stylua: ignore
local prettier_configs = {
  ".prettierrc", ".prettierrc.json", ".prettierrc.yaml", ".prettierrc.yml", ".prettierrc.json5", ".prettierrc.toml",
  ".prettierrc.js", ".prettierrc.cjs", ".prettierrc.mjs", ".prettierrc.ts", ".prettierrc.cts", ".prettierrc.mts",
  "prettier.config.js", "prettier.config.cjs", "prettier.config.mjs", "prettier.config.ts", "prettier.config.cts", "prettier.config.mts",
}

-- In Vite+ projects, `vp fmt` applies the `fmt` block in vite.config.ts. Otherwise a committed prettier
-- config wins over the personal fallback, so saves match the project's `prettier --write .`.
local function web(fallback)
  return function(bufnr)
    local f = vim.fs.root(bufnr, prettier_configs) and "prettier" or fallback
    return { "vp_fmt", f, stop_after_first = true }
  end
end

return {
  "stevearc/conform.nvim",
  opts = function()
    ---@type conform.setupOpts
    local opts = {
      default_format_opts = {
        timeout_ms = 3000,
        async = false,
        quiet = false,
        lsp_format = "fallback",
      },
      formatters_by_ft = {
        templ = { "templ" },
        php = function(bufnr)
          local filename = vim.api.nvim_buf_get_name(bufnr)
          local dir = vim.fs.dirname(filename)

          local found = vim.fs.find(function(name)
            return name == ".php-cs-fixer.php" or name == ".php-cs-fixer.dist.php"
          end, {
            upward = true,
            path = dir,
            type = "file",
          })

          if found and #found > 0 then
            return { "php" }
          else
            return { "pint" }
          end
        end,
        blade = { "blade-formatter", "rustywind" },
        yaml = web("yamlfix"),
        python = {
          "ruff_fix",
          "ruff_format",
          "ruff_organize_imports"
        },
        json = web("biome"),
        jsonc = web("biome"),
        json5 = web("biome"),
        markdown = function(bufnr)
          return vim.fs.root(bufnr, prettier_configs) and { "prettier" } or {}
        end,
        typescriptreact = web("prettier"),
        typescript = web("prettier"),
        javascript = web("prettier"),
        javascriptreact = web("prettier"),
        css = web("prettier"),
        html = web("prettier"),
        go = { "goimports" },
        cs = { "csharpier" },
        toml = { "taplo" },
        sql = function()
          local dialect = vim.b.sql_dialect
          if dialect == "postgresql" then
            vim.notify("Using PostgreSQL formatter")
            return { "sql_formatter_postgres" }
          elseif dialect == "mariadb" then
            vim.notify("Using MariaDB formatter")
            return { "sql_formatter_mariadb" }
          else
            return { "sql_formatter_mysql" }
          end
        end,
      },
      formatters = {
        injected = { options = { ignore_errors = true } },
        goimports = { prepend_args = { "-local", "app" } },
        vp_fmt = {
          command = util.from_node_modules("vp"),
          args = { "fmt", "--stdin-filepath", "$FILENAME" },
          stdin = true,
          cwd = util.root_file({ "vite.config.ts", "vite.config.mts", "vite.config.js" }),
          require_cwd = true,
        },
        php = function(bufnr)
          local filename = vim.api.nvim_buf_get_name(bufnr)
          local dir = vim.fs.dirname(filename)

          local found = vim.fs.find(function(name)
            return name == ".php-cs-fixer.php" or name == ".php-cs-fixer.dist.php"
          end, {
            upward = true,
            path = dir,
            type = "file",
          })

          if found and #found > 0 then
            vim.notify("Using php-cs-fixer: " .. found[1])
            return {
              command = util.find_executable({
                "vendor/bin/php-cs-fixer",
                vim.fn.stdpath("data") .. "/mason/bin/php-cs-fixer",
                "php-cs-fixer",
              }, "php-cs-fixer"),
              args = { "fix", "$FILENAME" },
              stdin = false,
            }
          else
            vim.notify("Falling back to pint")
            return {
              command = util.find_executable({
                "vendor/bin/pint",
                vim.fn.stdpath("data") .. "/mason/bin/pint",
                "pint",
              }, "pint"),
              args = { "$FILENAME" },
              stdin = false,
            }
          end
        end,
        formatters = {
          sql_formatter_postgres = {
            command = "sql-formatter",
            args = { "--language", "postgresql" },
            stdin = true,
          },
          sql_formatter_mysql = {
            command = "sql-formatter",
            args = { "--language", "mysql" },
            stdin = true,
          },
          sql_formatter_mariadb = {
            command = "sql-formatter",
            args = { "--language", "mariadb" },
            stdin = true,
          },
        },
        pint = {
          meta = {
            url = "https://github.com/laravel/pint",
            description = "Laravel Pint is an opinionated PHP code style fixer for minimalists.",
          },
          command = require("conform.util").find_executable({
            vim.fn.stdpath("data") .. "/mason/bin/pint",
            "vendor/bin/pint",
            "pint",
          }, "pint"),
          args = { "--config", vim.fn.fnamemodify(vim.fn.getcwd(), ":p:h") .. "/pint.json", "$FILENAME" },
          stdin = false,
        },
        yamlfix = function()
          return {
            env = {
              YAMLFIX_SEQUENCE_STYLE = "block_style",
              YAMLFIX_WHITELINES = "1",
              YAMLFIX_quote_representation = "\"",
              YAMLFIX_SECTION_WHITELINES = "2",
              YAMLFIX_quote_basic_values = "true",
              YAMLFIX_LINE_LENGTH = "120",
            },
          }
        end,
      },
    }
    return opts
  end,
}
