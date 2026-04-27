local ls = require("luasnip")
local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node

return {
  s("log", {
    t("console.log(`${JSON.stringify("),
    i(1, "value"),
    t(", null, 2)}`)"),
  }),
}
