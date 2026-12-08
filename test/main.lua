local luaunit = require("luaunit")

require("unit.utils.table")
require("unit.utils.color")
require("unit.utils.configmanager")
require("unit.utils.platform")
require("unit.utils.options")
require("unit.utils.math")

os.exit(luaunit.LuaUnit.run())
