<#
.SYNOPSIS
    xcss fade keyframes
.DESCRIPTION
    xcss fade keyframes.    
.NOTES
    ### fade keyframes

    Here's a fair number of fades for you.

    There are some standard opacity fades:
    
    * `fade-in`
    * `fade-out`

    As well as fades from and to a color, for example: 
    
    * `fade-to-black` fades the `color`.
    * `fade-to-black-box` fades the `color` and `background-color`.
#>
param()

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
$keyframes += foreach ($direction in 'in', 'out') {
    $keyframeName = "fade", $direction -join '-'
    
    $toOpacity = if ($direction -eq 'in') { 1 } else { 0 }
    $fromOpacity = if ($direction -eq 'in') { 0 } else { 1 }
    
    [Ordered]@{
        $keyframeName=
            [Ordered]@{
                "from"=@{opacity=$fromOpacity}
                "to"=@{opacity=$toOpacity}                
            }
    }    
}

$ColorOrder = @(
    'foreground', 'background',
        'black', 'red', 'green', 'yellow', 'blue', 'purple', 'cyan', 'white',
            'brightBlack', 'brightRed', 'brightGreen', 'brightYellow', 'brightBlue', 'brightPurple', 'brightCyan', 'brightWhite'
)

$keyframes += foreach ($boxed in '', 'box') {
    foreach ($direction in 'from', 'to') {
        foreach ($color in $ColorOrder) {
            $keyframeName = "fade", $direction, $color, $boxed -ne '' -join '-'
                        
            $fade = [Ordered]@{
                $keyframeName = [Ordered]@{
                    "$direction" = [Ordered]@{"opacity" = 
                        if ($direction -eq 'to') {
                            1
                        } else {
                            0
                        }
                    }
                }
            }
            
            $fade.$keyframeName."$direction".color = "var(--$color)"
            if ($boxed) {
                $fade.$keyframeName."$direction".'background-color' = "var(--$color)"
            }
                        
            $fade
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
