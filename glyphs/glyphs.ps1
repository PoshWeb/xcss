<#
.SYNOPSIS
    xcss glyphs
.DESCRIPTION
    xcss glyphs
.NOTES
    ### xcss glyphs

    There are a great number of standardized glyphs.

    [Unicode](https://unicode.org/) standardizes the names of common glyphs.

    There are glyphs for thousands of symbols and every character in every language.

    Each of these symbols can be simply used in CSS by their hex code.

    For example, `.smiling-face-with-sunglasses::before { '\1f60e'}`

    They can also often be copied and pasted into any document.

    This section of xcss contains glyph sets that _might_ be useful.

    If you need any of these glyphs, you can simply link to the stylesheet, for example:
    
    ~~~html
    <link rel='stylesheet' id='runic' href='https://xcss.org/glyphs/runes/runes.css' />
    ~~~
#>

#requires -module Emoji

param()


Push-Location $PSScriptRoot


$command = $MyInvocation.MyCommand

#region Article
$myName = $Command.Name -replace '\.ps1$'
$myHelp = if ($command.ScriptBlock.File) {
    Get-Help $Command.ScriptBlock.File
} else { $null }

$title = $myHelp.synopsis
$description = $myHelp.description.text -join [Environment]::NewLine

if ($page -isnot [Collections.IDictionary]) {
    $page = [Ordered]@{}
}

$page.Title = $title
$page.Description = $description

"<article>"

if ($myHelp.alertSet.alert.text) {
    $myHelp.alertSet.alert.text | 
        ConvertFrom-Markdown | 
        Select-Object -ExpandProperty Html    
}

$totalGlyphCount = 0
$glyphsByDirectory = @(
    "<ul>"
    Get-ChildItem -Recurse -Filter *.csv |
        Where-Object Name -ne 'blocks.csv' |
        Group-Object { $_.Directory.Name } |
        ForEach-Object  {
            $groupSymbolCount = @($_.Group | Import-Csv).Count
            $totalGlyphCount+=$groupSymbolCount
            "<li><a href='/$myName/$($_.Name)'>$($_.Name) ($groupSymbolCount)</a></li>"
        }
    "</ul>"
)

"<h4>$totalGlyphCount total glyphs</h4>"

$glyphsByDirectory

"</article>"

#endregion Article

Pop-Location