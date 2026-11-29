Push-Location $PSScriptRoot

# We want to generate a CSS file per json file
# and another css file for each directory of keyframes.
# and one last css file containing all keyframes
$allCss = @()
$allKeyframes = [Ordered]@{}
$cssByDirectory = [Ordered]@{}

foreach ($file in Get-ChildItem -Path $PSScriptRoot -Recurse -File) {
    if ($file.Extension -ne '.json') { continue }
    if ($file.Name -eq 'all.json') { continue }
    $fileData = $file | Get-Content -Raw | ConvertFrom-Json -AsHashtable
    $keyframeCss = $fileData | Get-CssKeyframe

    $cssFilePath = $file.FullName -replace '\.json$', '.css'
    
    $keyframeCss > $cssFilePath
    
    if (-not $cssByDirectory[$file.Directory.FullName]) {
        $cssByDirectory[$file.Directory.FullName] = @()
    }
    $cssByDirectory[$file.Directory.FullName] += $keyframeCss
    $allCss += $keyframeCss
    $firstKey = @($fileData.Keys)[0]
    $allKeyframes[$firstKey] = $fileData[$firstKey]
}

foreach ($directoryPath in $cssByDirectory.Keys) {
    $cssByDirectory[$directoryPath] > (
        Join-Path $directoryPath "$($directoryPath | Split-Path -Leaf).css"
    )
}

$allCss > ./all.css
$allKeyframes | ConvertTo-Json -Depth 5 > ./all.json
Pop-Location