-- Yazi init.lua — plugin activation
-- Docs: https://yazi-rs.github.io/docs/plugins/overview

-- Git status signs next to files
require("git"):setup()

-- Full borders around panes (square corners, no rounding)
require("full-border"):setup { type = ui.Border.PLAIN }

-- Enter directories with l / <Enter>, open files with o
require("smart-enter"):setup {
    open_multi = true,
}
