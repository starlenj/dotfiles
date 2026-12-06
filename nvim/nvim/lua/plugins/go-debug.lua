return {
  "leoluz/nvim-dap-go",
  dependencies = { "mfussenegger/nvim-dap" },
  -- Optional: loaded only when one of these debugger keys is used.
  keys = {
    { "<leader>dc", function() require("dap").continue() end, desc = "Debug: başlat / devam" },
    { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Debug: breakpoint" },
    { "<leader>dn", function() require("dap").step_over() end, desc = "Debug: sonraki satır" },
    { "<leader>di", function() require("dap").step_into() end, desc = "Debug: içeri gir" },
    { "<leader>do", function() require("dap").step_out() end, desc = "Debug: dışarı çık" },
    { "<leader>dq", function() require("dap").terminate() end, desc = "Debug: durdur" },
    { "<leader>dr", function() require("dap").repl.open() end, desc = "Debug: konsol" },
    { "<leader>dt", function() require("dap-go").debug_test() end, desc = "Go: mevcut testi debug et" },
  },
  opts = {},
}
