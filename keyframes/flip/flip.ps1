<#
.SYNOPSIS
    xcss flips and backflips
.DESCRIPTION
    xcss flip and backflip keyframes.
.NOTES
    ### flip keyframes

    Here's a few flips for you.

    A flip will rotate 180 degrees along one or more axis.

    A backflip will rotate -180 degrees along one or more axis.    
#>
param()

# Make sure we're in the right place.
Push-Location $PSScriptRoot

#region Include Help Article
$myName = $MyInvocation.MyCommand.Name -replace '\.ps1$'
$myHelp = Get-Help $MyInvocation.MyCommand.ScriptBlock.File
$title = $myHelp.synopsis
$description = $myHelp.description.text -join [Environment]::NewLine
if ($page -is [Collections.IDictionary]) {
    $page.Title = $title
    $page.Description = $description
}
"<article>"
$myHelp.alertSet.alert.text | 
    ConvertFrom-Markdown | 
    Select-Object -ExpandProperty Html
"</article>"
#endregion Include Help Article


#region Generate Keyframes
$keyframes = @(foreach ($direction in '', 'back') {
    foreach ($axis in 'x', 'y', 'z', 'xy', 'xyz') {
        $keyframeName = "${direction}flip", $axis -join ''
        $sign = if ($direction -eq 'back') { '-'} else {''}
        @{
            $keyframeName = @{
                "to" = @{
                    "transform" = @(
                        if ($axis -match 'x') {
                            "rotateX(${sign}180deg)"
                        }
                        if ($axis -match 'y') {
                            "rotateY(${sign}180deg)"
                        }
                        if ($axis -match 'z') {
                            "rotateZ(${sign}180deg)"
                        }
                    ) -join ' '                
                }
            }
        }                                
    }
})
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
Get-CssKeyframe -Keyframe $allKeyframes -OutputType json > "./$myName.json"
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
