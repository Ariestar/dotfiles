-- Yazi init.lua — plugin activation
-- Docs: https://yazi-rs.github.io/docs/plugins/overview

-- Git status signs next to files
require("git"):setup()

-- Rounded full borders around panes
require("full-border"):setup { type = ui.Border.ROUNDED }

-- Enter directories with l / <Enter>, open files with o
require("smart-enter"):setup {
    open_multi = true,
}
