-- Debugging via nvim-dap (Debug Adapter Protocol).
-- Python: nvim-dap-python drives debugpy, which mason installs into its own
-- venv. The *debuggee* runs on the project's interpreter: dap-python picks
-- $VIRTUAL_ENV, then ./venv or ./.venv (uv's default), then the adapter python.
return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      { "rcarriga/nvim-dap-ui", dependencies = { "nvim-neotest/nvim-nio" } },
      "mfussenegger/nvim-dap-python",
      "mason-org/mason.nvim",
    },
    keys = {
      { "<F5>", function() require("dap").continue() end, desc = "Debug: start / continue" },
      { "<F9>", function() require("dap").toggle_breakpoint() end, desc = "Debug: toggle breakpoint" },
      { "<F10>", function() require("dap").step_over() end, desc = "Debug: step over" },
      { "<F11>", function() require("dap").step_into() end, desc = "Debug: step into" },
      { "<F12>", function() require("dap").step_out() end, desc = "Debug: step out" },
      { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Debug: toggle breakpoint" },
      {
        "<leader>dB",
        function() require("dap").set_breakpoint(vim.fn.input("Condition: ")) end,
        desc = "Debug: conditional breakpoint",
      },
      { "<leader>dc", function() require("dap").run_to_cursor() end, desc = "Debug: run to cursor" },
      { "<leader>dl", function() require("dap").run_last() end, desc = "Debug: rerun last" },
      { "<leader>dr", function() require("dap").repl.toggle() end, desc = "Debug: toggle REPL" },
      { "<leader>dq", function() require("dap").terminate() end, desc = "Debug: terminate" },
      { "<leader>du", function() require("dapui").toggle() end, desc = "Debug: toggle UI" },
      { "<leader>de", function() require("dapui").eval() end, mode = { "n", "v" }, desc = "Debug: eval" },
      -- pytest/unittest under the cursor
      { "<leader>dt", function() require("dap-python").test_method() end, ft = "python", desc = "Debug: test method" },
      { "<leader>dT", function() require("dap-python").test_class() end, ft = "python", desc = "Debug: test class" },
      {
        "<leader>ds",
        function() require("dap-python").debug_selection() end,
        mode = "v",
        ft = "python",
        desc = "Debug: selection",
      },
    },
    config = function()
      local dap, dapui = require("dap"), require("dapui")

      -- debugpy is an adapter, not an LSP server, so install it through mason
      -- directly (same pattern as taplo in formatting.lua).
      local ok, registry = pcall(require, "mason-registry")
      if ok then
        local pkg = registry.get_package("debugpy")
        if not pkg:is_installed() then
          pkg:install()
        end
      end

      -- mason puts `debugpy-adapter` on PATH (stdpath("data")/mason/bin)
      require("dap-python").setup("debugpy-adapter")
      require("dap-python").test_runner = "pytest"

      dapui.setup()
      -- open the UI when a session starts, close it when it ends
      dap.listeners.before.attach.dapui_config = function() dapui.open() end
      dap.listeners.before.launch.dapui_config = function() dapui.open() end
      dap.listeners.before.event_terminated.dapui_config = function() dapui.close() end
      dap.listeners.before.event_exited.dapui_config = function() dapui.close() end

      vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
      vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DiagnosticWarn" })
      vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticOk", linehl = "Visual" })
    end,
  },
}
