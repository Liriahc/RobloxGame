-- Server entry point (runs in ServerScriptService)
local GameManager = require(script.GameManager)
local FeaturesManager = require(script.FeaturesManager)

GameManager.start()
FeaturesManager.start()
