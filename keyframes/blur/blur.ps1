<#
.SYNOPSIS
    xcss blurs
.DESCRIPTION
    xcss blur keyframes.
.NOTES
    ### xcss blur keyframes

    These keyframes make things blurry.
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

$keyframes = [Ordered]@{}
$keyframes['blur-in'] = [Ordered]@{
    from=@{filter='blur(.5rem)'}
    to=@{filter='blur(0rem)'}
}
$keyframes['blur-out'] = [Ordered]@{
    from=@{filter='blur(0rem)'}
    to=@{filter='blur(.5rem)'}
}
$keyframes['blur-blink'] = [Ordered]@{
    '0%,100%'=@{filter='blur(0rem)'}
    '50%'=@{filter='blur(.5rem)'}
}
$keyframes['blur-pulse'] = [Ordered]@{
    '0%,50%,100%'=@{filter='blur(0rem)'}
    '25%,75%'=@{filter='blur(.5rem)'}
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
