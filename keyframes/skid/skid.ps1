<#
.SYNOPSIS
    xcss skid keyframes
.DESCRIPTION
    xcss skid keyframes

    These keyframes skew slightly and then slowly return to normal
.NOTES
    The skid defaults to `30deg`
#>
param(
[string]
$Skid = '30deg'
)

# Make sure we're in the right place.
Push-Location $PSScriptRoot

#region Include Help
$myName = $MyInvocation.MyCommand.Name -replace '\.ps1$'
$myHelp = Get-Help $MyInvocation.MyCommand.ScriptBlock.File
$title = $myHelp.synopsis
$description = $myHelp.description.text -join [Environment]::NewLine
if ($page -is [Collections.IDictionary]) {
    $page.Title = $title
    $page.Description = $description
}
$myHelp.alertSet.alert.text | 
    ConvertFrom-Markdown | 
    Select-Object -ExpandProperty Html
#endregion Include Help


#region Generate Keyframes

$keyframes = @()

# Classic fades first:
$keyframes += foreach ($direction in 'left', 'right', 'up', 'down') {
    $keyframeName = "skid-$direction"
    $skewAxis = if ($direction -in 'left','right') { 'X'} else { 'Y' }
    $sign = if ($direction -in 'down','left') { } else { '-' }    
    [Ordered]@{
        $keyframeName = [Ordered]@{
            "20%" = @{
                "transform" = "skew$skewAxis($($sign)$Skid)"
            }            
            "0%,100%" = @{
                "transform" = "skew$skewAxis(0deg)"
            }
        }
    }
}

#endregion Generate Keyframes

#region Export Keyframes
# Now that we have all of our keyframes calculated,
# let's make them into CSS and JSON.
$cssKeyframes = $keyframes | Get-CssKeyframe 
$cssKeyframes > "./$myName.css"
$allKeyframes = [Ordered]@{}
foreach ($keyframe in $keyframes) {
    $animationName = @($keyframe.Keys)[0]
    $keyframe | Get-CssKeyframe -OutputType json > "./$animationName.json"
    $keyframe | Get-CssKeyframe > "./$animationName.css"
    $allKeyframes[$animationName] = $keyframe
}
$keyframes | Get-CssKeyframe -OutputType json > "./$myName.json"
#endregion Export Keyframes

"<style>$cssKeyframes</style>"
if (Test-Path ../../keyframes/show.ps1) {
    ../../keyframes/show.ps1 -KeyframeDefinition $allKeyframes -SelectType Both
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

