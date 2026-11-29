param(
[string[]]
$KeyframeName,

[Collections.IDictionary]
$KeyframeDefinition,

[ValidateSet('Select','Input','Both')]
[string]
$SelectType = 'Select',

[string]
$DefaultKeyframe,

[string]
$SyncNameClass = 'sync-animation-name',

[string]
$SyncDurationClass = 'sync-animation-duration',

[string]
$AnimationDurationVariable = '--animation-duration',

[string]
$TargetClass = 'show-animation',

[string]
$PreviewClass = 'preview-animation',

[Alias('MinDur')]
[TimeSpan]
$MinimumDuration = [TimeSpan]::FromSeconds(0.4),

[Alias('MaxDur')]
[TimeSpan]
$MaximumDuration = [TimeSpan]::FromSeconds(5),

[Alias('DefDur','Dur')]
[TimeSpan]
$DefaultDuration = [TimeSpan]::FromSeconds(2.5)
)

if (-not $KeyframeName) {
    if ($KeyframeDefinition) {
        $KeyframeName = @($KeyframeDefinition.Keys)
    } else {
        $KeyframeName = @(Get-ChildItem -Path $PSScriptRoot -Recurse -Filter *.css | 
            Select-String '@keyframes\s{1,}(?<name>\S+)' -AllMatches  |
            ForEach-Object {
                foreach ($match in $_.Matches) {
                    $match.Groups['name'].value
                }
            } |
            Select-Object -Unique |
            Sort-Object)
    }
}


@"
<script>
function SelectAnimation(element, options = $([PSCustomObject]@{
    targetClass = $TargetClass
    syncNameClass = $SyncNameClass
} | ConvertTo-Json)) {
    if (options?.targetClass) {    
        for (const previewAnimation of
            [...document.getElementsByClassName(options?.targetClass)]) {
            previewAnimation.innerHTML = ``
<span class='preview-animation `${element.value}'>`${element.value}</span>
``
        }
    }

    if (options?.syncNameClass) {
        for (const syncAnimation of 
            [...document.getElementsByClassName(options?.syncNameClass)]) {
            syncAnimation.value = element.value
        }    
    }        
}

function SelectAnimationSpeed(element, options = $([PSCustomObject]@{
    previewClass = $PreviewClass
    syncDurationClass = $SyncDurationClass
} | ConvertTo-Json)) {
    if (! options?.previewClass) { return } 
    
    for (const previewAnimation of [
        ...document.getElementsByClassName(options?.previewClass)
    ]) {
        const dur = ```${element.value}s``
        previewAnimation.style.setProperty('$AnimationDurationVariable', dur)

        if (! options?.syncDurationClass) { continue } 
        for (const speedLabel of [
            ...document.getElementsByClassName(options?.syncDurationClass)
        ]) {
            speedLabel.innerText = dur;    
        }        
    }
}

function SelectRandomAnimation(options = $([PSCustomObject]@{
    syncNameClass = $SyncNameClass
} | ConvertTo-Json)) {

    if (options?.syncNameClass) {
        for (const syncAnimation of 
            [...document.getElementsByClassName(options?.syncNameClass)]
        ) {
            if (! syncAnimation.length) { continue }
            var randomNumber = Math.floor(Math.random() * syncAnimation.length);
            syncAnimation.selectedIndex = randomNumber
            SelectAnimation(syncAnimation)
            break                        
        }    
    }
}
</script>

<style>
.show-animation {  }
:root { ${AnimationDurationVariable}: $($DefaultDuration.TotalSeconds)s; }
.preview-animation {
    display: inline-block;
    font-size: 2rem;
    animation-duration: var($AnimationDurationVariable); 
    animation-iteration-count: infinite;
}
.centergrid { display: grid; place-items: center;}
</style>

<div class='centergrid'>
<div class='show-animation'></div>
"@

if (-not $DefaultKeyframe) { $DefaultKeyframe = $KeyframeName[0]}
if ($SelectType -in 'input', 'both') {

"<datalist id='animation-list'>"
foreach ($animationName in $KeyframeName) {
    "<option $(if ($animationName -eq $DefaultKeyframe) { 'selected'})>$animationName</option>"
}
"</datalist>"

"<input class='$($SyncNameClass)' name='animation-name' list='animation-list' onchange='SelectAnimation(this)'></input>"

}

if ($SelectType -in 'select', 'both') {

"<select class='$($SyncNameClass)' onchange='SelectAnimation(this)'>"

foreach ($animationName in $KeyframeName) {
    "<option $(if ($animationName -eq $DefaultKeyframe) { 'selected'})>$animationName</option>"
}
"</select>"

}
"<button onclick='SelectRandomAnimation()'>Random</button>"

"<input type='range' id='input-animation-speed' name='volume' min='$(
    $($MinimumDuration.TotalSeconds)
)' value='$(
    $DefaultDuration.TotalSeconds
)' max='$(
    $MaximumDuration.TotalSeconds
)' step='0.1' onchange='SelectAnimationSpeed(this)' />
<label for='input-animation-speed' id='animation-speed-label' class='$SyncDurationClass'>$($DefaultDuration.TotalSeconds)s</label>"

"<script>
for (const element of 
    [...document.getElementsByClassName('$SyncNameClass')]
) {
    if (element.value) {
        SelectAnimation(element)    
    }
    
}
</script>"
"</div>"