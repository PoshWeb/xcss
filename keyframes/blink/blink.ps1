<#
.SYNOPSIS
    xcss blink keyframes
.DESCRIPTION
    xcss keyframes for blinks.
.NOTES
    ### xcss blinks

    Use sparingly.
    
    Blinking effects can be _very_ annoying.
#>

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

$ColorOrder = @(
    'background',
        'black', 'red', 'green', 'yellow', 'blue', 'purple', 'cyan', 'white',
            'brightBlack', 'brightRed', 'brightGreen', 'brightYellow', 'brightBlue', 'brightPurple', 'brightCyan', 'brightWhite'    
)

$keyframes['blink-opacity'] = [Ordered]@{
    "0%, 100%" = @{opacity=1}
    "50%" = @{opacity=0}
}


foreach ($boxed in '', '-box') {
    foreach ($color in $ColorOrder) {
        $keyframeName = "blink-${color}$boxed"
        
        $keyframe = [Ordered]@{
            $keyframeName = [Ordered]@{
                "0%, 100%" = [Ordered]@{
                    "color" = "var(--foreground)"
                }
                "50%" = [Ordered]@{
                    "color" = "var(--$color)"
                }                
            }
        }
        
        if ($boxed) {
            $keyframe[$keyframeName].'0%, 100%'.'background-color' =
                "var(--background)"
            $keyframe[$keyframeName].'50%'.'background-color' =
                "var(--$color)"
        }
        $keyframes[$keyframeName] = $keyframe[$keyframeName]
        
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
