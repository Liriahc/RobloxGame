-- Server entry point (runs in ServerScriptService)
local GameManager = require(script.GameManager)
local FeaturesManager = require(script.FeaturesManager)
local VisualsManager = require(script.VisualsManager)

VisualsManager.start()
GameManager.start()
FeaturesManager.start()
