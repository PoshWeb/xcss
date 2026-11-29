
<#
.SYNOPSIS
    xcss symbol glyphs
.DESCRIPTION
    xcss glyphs for symbols
.NOTES
    ### xcss symbol glyphs

    Technically speaking, all glyphs are symbols.

    Practically speaking, 
    this page contains symbols that do not have a more obvious general category.
.LINK
    https://xcss.org/glyphs/symbols
#>
#requires -Module Emoji
param(
# The unicode blocks that contain symbol glyphs
[string[]]
$SymbolBlocks = @(    
    'emoticons'
    'miscellaneous symbols and pictographs'
    'supplemental symbols and pictographs'
    'transport and map symbols'
    'dingbats'
    'ornamental dingbats',
    'symbols for legacy computing',
    'optical character recognition',
    'miscellaneous symbols',
    'letterlike symbols',
    'miscellaneous technical',
    'general punctuation'
    'supplemental punctuation',
    'currency symbols'
    'control pictures'
),

[Collections.IDictionary]
$SymbolFriendlyName = [Ordered]@{
    'emoticons' = 'symbols-emoticon'
    'miscellaneous symbols and pictographs' = 'symbols-emoji-misc'
    'supplemental symbols and pictographs' = 'symbols-emoji-extra'
    'transport and map symbols' = 'symbols-emoji-maps'
    'dingbats' = 'symbols dingbats'
    'ornamental dingbats' = 'symbols-dingbats-ornamental'
    'symbols for legacy computing' = 'symbols-legacy'
    'miscellaneous technical' = 'symbols-technical'
    'optical character recognition' = 'symbols-ocr'
    'miscellaneous symbols' = 'symbols-misc'
    'letterlike symbols' = 'symbols-letterlike'
    'general punctuation' = 'symbols-punctuation'
    'supplemental punctuation' = 'symbols-punctuation-extra'
    'currency symbols' ='symbols-currency'
    'control pictures' = 'symbols-control'
}
)

# Make sure we're in the right place
Push-Location $PSScriptRoot

#region Output
if (Test-Path ../show.ps1) {
    ../show.ps1 -BlockName $SymbolBlocks -Command $MyInvocation.MyCommand -BlockFriendlyName $SymbolFriendlyName
} else {
    @(
        $ShapeBlocks
    ) | Sort-Object
}
#endregion Output

Pop-Location