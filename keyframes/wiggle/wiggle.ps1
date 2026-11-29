<#
.SYNOPSIS
    Wiggly keyframes
.DESCRIPTION
    Generates wiggle keyframes.
.NOTES
    Wiggles may be considered cute or annoying
#>
param(
$WiggleX = '20deg',
$WiggleY = '10deg',
$WiggleZ = '5deg'
)

# Make sure we're in the right place.
Push-Location $PSScriptRoot

#region Include Help
$myName = $MyInvocation.MyCommand.Name -replace '\.ps1$'
$myHelp = Get-Help $MyInvocation.MyCommand.ScriptBlock.File
$title = $myHelp.synopsis
$description = $myHelp.description.text -join [Environment]::NewLine
if ($page -isnot [Collections.IDictionary]) {
    $page = [Ordered]@{}
}
$page.Title = $title
$page.Description = $description
"<article>"
$myHelp.alertSet.alert.text | 
    ConvertFrom-Markdown | 
    Select-Object -ExpandProperty Html
"</article>"
#endregion Include Help


#region Generate Keyframes

$keyframes = [Ordered]@{}

foreach ($axis in 'X','Y','Z') {
    foreach ($direction in '', '-reverse') {
        $keyframeName = "wiggle$($axis.ToLower())$($direction)"
        $wiggleAmount = 
            switch ($axis) {
                X { $WiggleX }
                Y { $WiggleY }
                Z { $WiggleZ }
            }
        $keyFrame = [Ordered]@{
            "$keyframeName" = [Ordered]@{
                "0%, 100%" = 
                    if ($direction -match 'reverse') {
                        @{transform="rotate$axis($wiggleAmount)"}
                    } else {
                        @{transform="rotate$axis(-$wiggleAmount)"}
                    }
                "50%" = 
                    if ($direction -match 'reverse') {
                        @{transform="rotate$axis(-$wiggleAmount)"}
                    } else {
                        @{transform="rotate$axis($wiggleAmount)"}
                    }
            }
        }
        $keyframes[$keyframeName] = $keyframe[$keyframeName]
    }
}


foreach ($direction in '', '-reverse') {
    $keyframes["wiggle3d$Direction"] = [Ordered]@{
        "0%, 100%" = 
            if ($direction -match 'reverse') {
                @{transform="rotateX($WiggleX) rotateY($WiggleY) rotateZ($WiggleY)"}
            } else {
                @{transform="rotateX(-$WiggleX) rotateY(-$WiggleY) rotateZ(-$WiggleY)"}
            }
        "50%" = 
            if ($direction -match 'reverse') {
                @{transform="rotateX(-$WiggleX) rotateY(-$WiggleY) rotateZ(-$WiggleY)"}
            } else {
                @{transform="rotateX($WiggleX) rotateY($WiggleY) rotateZ($WiggleY)"}
            }
    }
}


#endregion Generate Keyframes

#region Export Keyframes
#Now that we have all of our keyframes calculated, let's make them into CSS and JSON.
$jsonKeyframes = $keyframes | ConvertTo-Json -Depth 5
$jsonKeyframes > "./$myName.json"
$cssKeyframes = Get-CssKeyframe -Keyframe $keyframes 
$cssKeyframes > "./$myName.css"

foreach ($animationName in $keyframes.Keys) {
    $keyframe = [Ordered]@{$animationName=$keyframes[$animationName]}
    $keyframe | ConvertTo-Json -Depth 5 > "./$animationName.json"
    $keyframe | Get-CssKeyframe > "./$animationName.css"
}
#endregion Export Keyframes

"<style>$cssKeyframes</style>"

if (Test-Path ../../keyframes/show.ps1) {
    ../../keyframes/show.ps1 -KeyframeDefinition $keyframes -SelectType Both
}

#region View Source
"<details id='view-source'>"
"<summary>View Source</summary>"
"<pre><code class='language-powershell'>"
[Web.HttpUtility]::HtmlEncode("$($MyInvocation.MyCommand.ScriptBlock)")
"</code></pre>"
"</details>"
#endregion View Source
    
Pop-Location
