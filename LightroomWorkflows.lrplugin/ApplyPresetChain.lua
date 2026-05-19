local LrApplication = import "LrApplication"
local LrTasks = import "LrTasks"

LrTasks.startAsyncTask(function()

    local catalog = LrApplication.activeCatalog()

    catalog:withWriteAccessDo(
        "Apply Preset Chain",
        function()

            local presetNames = {
                "Soften Skin",
                "Auto: Exp+Denoise+Eyes",
                "Auto: Fix Overcompensation",
                "Low Midpoint Contrast Correction"
            }

            local presetsByName = {}

            local folders = LrApplication.developPresetFolders()

            for _, folder in ipairs(folders) do
                local presets = folder:getDevelopPresets()

                for _, preset in ipairs(presets) do
                    local name = preset:getName()

                    for _, desiredName in ipairs(presetNames) do
                        if name == desiredName then
                            presetsByName[name] = preset
                        end
                    end
                end
            end

            for _, presetName in ipairs(presetNames) do
                if not presetsByName[presetName] then
                    error("Couldn't find preset: " .. presetName)
                end
            end

            local photos = catalog:getTargetPhotos()

            for _, photo in ipairs(photos) do

                for _, presetName in ipairs(presetNames) do
                    photo:applyDevelopPreset(
                        presetsByName[presetName]
                    )

                    if presetName == "Auto: Exp+Denoise+Eyes" then
                        photo:quickDevelopAdjustImage(
                            "Shadows",
                            0
                        )
                    end
                end
            end
        end
    )

end)
