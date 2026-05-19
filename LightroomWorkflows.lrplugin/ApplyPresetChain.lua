local LrApplication = import "LrApplication"
local LrTasks = import "LrTasks"
local LrDialogs = import "LrDialogs"


LrTasks.startAsyncTask(function()

    local catalog = LrApplication.activeCatalog()

    catalog:withWriteAccessDo(
        "Apply Preset Chain",
        function()

            local presetAName = "Soften Skin"
            local presetBName = "Auto: Exp+Denoise+Eyes"
            local presetCName = "Auto: Fix Overcompensation"

            local presetA
            local presetB
            local presetC

            local folders = LrApplication.developPresetFolders()

            for _, folder in ipairs(folders) do
              local presets = folder:getDevelopPresets()

                for _, preset in ipairs(presets) do
                    local name = preset:getName()

                    if name == presetAName then
                        presetA = preset
                    elseif name == presetBName then
                        presetB = preset
                    elseif name == presetCName then
                        presetC = preset
                    end
                end
            end

            if not presetA then
                error("Couldn't find preset: " .. presetAName)
            end

            if not presetB then
                error("Couldn't find preset: " .. presetBName)
            end

            if not presetC then
                error("Couldn't find preset: " .. presetCName)
            end

            local photos = catalog:getTargetPhotos()

            for _, photo in ipairs(photos) do
                photo:applyDevelopPreset(presetA)
                photo:applyDevelopPreset(presetB)
                photo:quickDevelopAdjustImage("Shadows", 0)
                photo:applyDevelopPreset(presetC)
            end
        end
    )

end)
