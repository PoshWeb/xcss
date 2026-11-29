<#
.SYNOPSIS
    xcss keyframes
.DESCRIPTION
    We've got a lot of keyframes.
#>
[Reflection.AssemblyMetaData("SomeKey", "SomeValue")]
param()
Push-Location $PSScriptRoot

./sync.ps1

$allKeyframeCss = Get-Content -Path ./all.css -Raw
$allKeyframes = Get-Content -Path ./all.json -Raw | ConvertFrom-Json -AsHashtable

"Want some keyframes?  We've got $($allKeyframes.Count)"

$localCssFile = Get-ChildItem |
    Where-Object Name -eq "$(
        $PSScriptRoot | 
            Split-Path -Leaf
    ).css"


$animationNames = @($allKeyframes.Keys) | Sort-Object

"<style>"
$allKeyframeCss
":root { --duration: 4.2s; }"
".preview-block {     
    animation-duration: var(--duration); animation-iteration-count: infinite; display: inline-block;
}"

".preview-and-select { display: grid; place-content: center; text-align: center; vertical-align: middle; height: 100vh; font-size: 2.1rem }"

"</style>"

"<div class='preview-and-select'>"
"<div id='preview-animation'>"
"</div>"
"<script>"
@"
function SelectAnimation(element) {
    const previewAnimation = document.getElementById('preview-animation')
    previewAnimation.innerHTML = ``
<span class='preview-block `${element.value}'>`${element.value}</span>
``
    var selectAnimation = document.getElementById('select-animation')
    if (selectAnimation) { selectAnimation.value = element.value }
    var inputAnimation = document.getElementById('input-animation-name')
    if (inputAnimation) { inputAnimation.value = element.value }
}

function SelectAnimationSpeed(element) {
    const previewAnimation = document.getElementById('preview-animation')
    const dur = ```${element.value}s``
    previewAnimation.style.setProperty('--duration', dur)
    document.getElementById('animation-speed-label').innerText = dur
}
"@
"</script>"
"<datalist id='animation-list'>$(foreach ($animationName in $animationNames) {
        "<option>$animationName</option>"
})</datalist>"
"<input id='input-animation-name' name='animation-name' list='animation-list' onchange='SelectAnimation(this)'></input>"
"<select id='select-animation' onchange='SelectAnimation(this)'>"
foreach ($animationName in $animationNames) {
        "<option>$animationName</option>"
}
"</select>"

"<input type='range' id='input-animation-speed' name='volume' min='1' value='4.2' max='10' step='0.1' onchange='SelectAnimationSpeed(this)'/>
<label for='input-animation-speed' id='animation-speed-label'>Duration</label>"
"</div>"

Pop-Location

return




"<style>"
$allKeyframeCss
foreach ($n in 1..10) {
    ".for$n { animation-duration: ${n}s; }"
}
".infinite { animation-iteration-count: infinite; }"
".forwards { animation-fill-mode: forwards; }"

".example {
    display: inline-block;
    text-align: center;
    font-size: 2em;
    padding: 1em;
    animation-duration: 2s;
}"

"code { text-align: left; }"

".example p { text-align:center; }"
".example-container { text-align:center; overflow: hidden; }"

"</style>"
"<div class='example-container'>"
'<div>'
"<h2 id='Examples'>Examples</h2>"

    @(
        @(foreach ($key in ($allKeyframes.Keys | Sort-Object)) {
            
            "<pre>"
            "<code class='language-css'>"
            [Web.HttpUtility]::HtmlEncode(
                ([Ordered]@{$key = $allKeyframes[$key]} | Get-CssKeyframe)
            )
            "</code>"
            "</pre>"
            "<p class='$key example infinite for5'>$key</p>"
        }) -join [Environment]::NewLine
    ) -join '</div><div>'
'</div>'
"</div>"

"<details>"
"<summary>"
"View Source"
"</summary>"
"<pre><code class='language-powershell'>"
[Web.HttpUtility]::HtmlEncode($MyInvocation.MyCommand.ScriptBlock)
"</code></pre>"
"</details>"

Pop-Location