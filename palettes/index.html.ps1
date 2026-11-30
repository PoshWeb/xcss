<#
.SYNOPSIS
    xcss palettes
.DESCRIPTION
    Plenty of Palettes
.NOTES
    Want a palette?  We've got plenty.
#>
param(
[PSObject]
$Palette
)

if ($PSScriptRoot) { Push-Location $PSScriptRoot }

$palettePreviewEllipse = Get-Content ./ellipse.svg -Raw

function colorRectangle() {

    $colorOrder = 
        'black', 'brightBlack', 'red', 'brightRed', 
        'green','brightGreen',  'blue', 'brightBlue', 
        'yellow', 'brightYellow', 'purple', 'brightPurple',
        'cyan', 'brightCyan', 'white', 'brightWhite'

    $index = 0
    $rowHeight = 25
    $columnWidth = 25
    
    "<svg xmlns='http://www.w3.org/2000/svg' width='100%' height='100%'>"
    foreach ($row in 0..3) {
        foreach ($column in 0..3) {
            $color = $colorOrder[$index % $colorOrder.Count]
            "<rect class='$color-fill' x='$($column * 25)%' y='$($row * 25)%' width='$columnWidth%' height='$rowHeight%'>"
                
            "</rect>"

            $index++
        }
    }
    "</svg>"
}


function paletteInstructions([string]$Summary, [switch]$Open) {
    "<details name='palette-instructions' $(if ($open) {"open=''"})>"
    "<summary>$Summary</summary>"
    $input -join [Environment]::NewLine
    "</details>"
}

filter viewPalette {
    $palette = $palettes[$_]
    if (-not $palette) { return }
    "<style>
    
    .demoContainer {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
        gap: 2em;
        margin: 2em;
    }

    h1, h2 { text-align: center }

    .palette-links, .palette-info {
        display: grid; place-items: center;
    }
    .palette-tabs {
        display: grid;
        place-content: center;
        justify-content: space-evenly;
    }    

    .field-sizing-content {
        field-sizing: content;
    }
        
    </style>"    
    "<h1>"
    "<a class='palette-link' href='/palettes/$($palette.FileName)'>"
    "<span class='palette-name'>$([Web.HttpUtility]::HtmlEncode($palette.Name))</span>"
    "</a>"
    "</h1>"
    
    "<h2><a href='/palettes'>$($palettes.Count) palettes</a></h2>"

    "<section class='palette-info'>"
        "<section class='palette-by-line'>"
        if ($palette.By) {
            "By <a class='palette-by-link' href='https://github.com/$($palette.By.UserName)/'>$(
                $palette.By.UserName   
            )</a>"
        }
        "</section>"
    "</section>"

    "<section class='palette-links'>"        
        "<a class='palette-css-link' href='/palettes/$($palette.FileName)/$($palette.FileName).css'>$(
            $palette.FileName
        ).css</a>"
    "</section>"

    $paletteTabs = [Ordered]@{
        Demo = @(
            "<div class='demoContainer'>"
                "<div>"
                $palettePreviewEllipse
                "</div>"
            "</div>"
        )
        Rectangle = @(
            "<div class='demoContainer'>"        
                "<div>"
                colorRectangle
                "</div>"
            "</div>"        
        )
        Link = @"
<textarea readonly class='palette-html-link field-sizing-content'>$(
[Web.HttpUtility]::HtmlEncode(
"<link rel='stylesheet' id='palette' href='https://xcss.org/palettes/$($palette.FileName)' />"    
)
)</textarea>
"@
        Terminal = @"
<textarea readonly class='palette-terminal-demo-link field-sizing-content'>$(
[Web.HttpUtility]::HtmlEncode(
"Invoke-RestMethod https://xcss.org/palettes/$($palette.FileName)/$($palette.FileName).ansi.demo.txt"    
)
)</textarea>
"@
        Table = @"
|ANSI  |Color       |Sample                       |
|------|------------|-----------------------------|
|ANSI0 |Black       |<span class='ANSI0'>█</span> |
|ANSI1 |Red         |<span class='ANSI1'>█</span> |
|ANSI2 |Green       |<span class='ANSI2'>█</span> |
|ANSI3 |Yellow      |<span class='ANSI3'>█</span> |
|ANSI4 |Blue        |<span class='ANSI4'>█</span> |
|ANSI5 |Purple      |<span class='ANSI5'>█</span> |
|ANSI6 |Cyan        |<span class='ANSI6'>█</span> |
|ANSI7 |White       |<span class='ANSI7'>█</span> |
|ANSI8 |BrightBlack |<span class='ANSI8'>█</span> |
|ANSI9 |BrightRed   |<span class='ANSI9'>█</span> |
|ANSI10|BrightGreen |<span class='ANSI10'>█</span>|
|ANSI11|BrightYellow|<span class='ANSI11'>█</span>|
|ANSI12|BrightBlue  |<span class='ANSI12'>█</span>|
|ANSI13|BrightPurple|<span class='ANSI13'>█</span>|
|ANSI14|BrightCyan  |<span class='ANSI14'>█</span>|
|ANSI15|BrightWhite |<span class='ANSI15'>█</span>|
"@ |
    ConvertFrom-Markdown |
    Select-Object -ExpandProperty html
            
    }

    /includes/tabs $paletteTabs -TabName palette-tabs    
    "<script type='module'>"
@"

const paletteLink = document.getElementById("palette");

// Palettes 
function updatePaletteLinks() {
    var paletteName = getComputedStyle(paletteLink).getPropertyValue('--name');
    var paletteFileName = getComputedStyle(paletteLink).getPropertyValue('--paletteFileName');
    const paletteBy = getComputedStyle(paletteLink).getPropertyValue('--by');    

    const paletteRef = ``/palettes/`${paletteFileName}/`${paletteFileName}.css``

    for (const byline of [...document.querySelectorAll('.palette-by-line')]) {
        byline.style.display = 'none'
    }
                
    if (paletteBy.length > 0) {
        for (const byline of [...document.querySelectorAll('.palette-by-line')]) {
            byline.style.display = 'block'
        }
        for (const byLink of [...document.querySelectorAll('.palette-by-link')]) {
            byLink.innerText = paletteBy
            byLink.href = ``https://github.com/`${paletteBy}``
        }
    }

    for (const nameElement of [...document.querySelectorAll('.palette-name')]) {
        nameElement.innerText = paletteName
    }

    for (const linkElement of [...document.querySelectorAll('.palette-link')]) {
        linkElement.href = ``https://xcss.org/palettes/`${paletteFileName}``
    }
        

    for (const htmlLink of [...document.querySelectorAll('.palette-html-link')]) {
        htmlLink.innerText = ``<link rel='stylesheet' id='palette' href='`${paletteRef}' />``
    }

    for (const terminalDemoLink of [...document.querySelectorAll('.palette-terminal-demo-link')]) {
        terminalDemoLink.innerText =
            ``Invoke-RestMethod https://xcss.org/palettes/`${paletteFileName}/`${paletteFileName}.ansi.demo.txt``
    }

    for (const linkElement of [...document.querySelectorAll('.palette-css-link')]) {
        linkElement.href = ``/palettes/`${paletteFileName}/`${paletteFileName}.css``
        linkElement.innerText = ```${paletteFileName}.css``
    }

    for (const linkElement of [...document.querySelectorAll('.palette-css-cdn-link')]) {
        linkElement.href = 
            ``https://cdn.jsdelivr.net/gh/PoshWeb/xcss@latest/palettes/`${paletteFileName}/`${paletteFileName}.css``
    }
    
    window.history.replaceState({}, "", ``/palettes/`${paletteFileName}``);
    document.title = ```${paletteName} | xcss palettes``;
}

paletteLink.addEventListener('load', updatePaletteLinks)
const paletteObserver = new MutationObserver(function(mutations) {
    mutations.forEach(function(mutationRecord) {
        console.log('palette changing');        
        console.log(mutationRecord);
        // Give it a bit to update the stylesheet
        setTimeout(50, updatePaletteLinks())
    });
});


paletteObserver.observe(paletteLink, { attributes : true, attributeFilter : ['href'] })
"@
    "</script>"    
}

$title = 'xcss palettes'

$allPalettes = Get-Content -Path ./all.json | ConvertFrom-Json

$palettes = [Ordered]@{}
foreach ($property in $allPalettes.psobject.Properties) {
    $palettes[$property.Name] = $property.Value
}

if ($site.Palette) {
    $site.Palette | viewPalette
} else {
    "Konsolas" | viewPalette
}

$layout = if ($site.Layout) {
    $site.Layout
} else {
    Get-Command ../layout.ps1
}

$progress = [Ordered]@{ID = Get-Random}
$progress.Status = "Generating Palette Pages"

$total = $palettes.Count
$counter = 0 
foreach ($paletteName in $palettes.Keys) {    
    $paletteDirectory = Get-Item -Path (
        Join-Path $PSScriptRoot $palettes[$paletteName].FileName
    ) -ErrorAction 'Continue'
    if (-not $paletteDirectory) {
        Write-Warning "Could not locate $paletteName"
        continue
    }

    $progress.Activity = $paletteName
    $progress.PercentComplete = (++$counter*100)/$total
    Write-Progress @progress
    $paletteHtml = $paletteName | viewPalette
    $paletteLayout = [Ordered]@{}
    $(
        if ($layoutParameters -is [Collections.IDictionary]) {
            $paletteLayout += $layoutParameters
        }
    )
    $paletteLayout.title = "$paletteName | xcss palettes"
    $paletteLayout.PaletteName = $palettes[$paletteName].FileName 
    $paletteHtml = $paletteHtml | . $layout @paletteLayout
    foreach ($destination in 'index.html', "$($palettes[$paletteName].FileName).html") {
        $paletteIndex = Join-Path $paletteDirectory.FullName index.html
        $paletteHtml > "$paletteIndex"
    }        
}
 
$progress.Remove('PercentComplete')
$progress.Completed = $true
Write-Progress @progress
if ($PSScriptRoot) { Pop-Location }