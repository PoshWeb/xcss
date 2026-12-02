
<#
.SYNOPSIS
    xcss ancient glyphs
.DESCRIPTION
    xcss glyphs for ancient languages
.NOTES
    ### xcss ancient glyphs

    There are modern code points for ancient glyphs.

    These glyphs are included in many fonts.
.LINK
    https://xcss.org/glyphs/ancient
#>
#requires -Module Emoji
param(
# The unicode blocks that contain ancient glyphs
[string[]]
$AncientBlocks = @(
    'ancient symbols',
    'ancient greek numbers',    
    'cuneiform'
    'cuneiform numbers and punctuation'
    'early dynastic cuneiform'
    'imperial aramaic'
    'linear a'
    'linear b ideograms'
    'linear b syllabary'
    'phaistos disc'
),

[Collections.IDictionary]
$AncientFriendlyName = [Ordered]@{        
    'cuneiform' = 'ancient-cuneiform'
    'cuneiform numbers and punctuation' = 'ancient-cuneiform-numbers-and-punctuation'
    'early dynastic cuneiform' = 'ancient-cuneiform-early-dynastic'
    'imperial aramaic' = 'ancient-imperial-aramaic'
    'linear a' = 'ancient-linear-a'
    'linear b ideograms' = 'ancient-linear-b-ideograms'
    'linear b syllabary' = 'ancient-linear-b-syllabary'
    'phaistos disc' = 'ancient-phaistos-disc'
}
)

# Make sure we're in the right place
Push-Location $PSScriptRoot

#region Output
if (Test-Path ../show.ps1) {
    ../show.ps1 -BlockName $AncientBlocks -BlockFriendlyName $AncientFriendlyName -Command $MyInvocation.MyCommand
} else {
    $AncientBlocks
}
#endregion Output

Pop-Location