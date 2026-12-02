local luaunit = require("luaunit")

require("unit.utils.table")
require("unit.utils.color")
require("unit.utils.configmanager")
require("unit.utils.platform")

os.exit(luaunit.LuaUnit.run())
