
<#
.SYNOPSIS
    xcss shape glyphs
.DESCRIPTION
    xcss glyphs for simple shapes
.NOTES
    ### xcss shape glyphs

    There are a surpisingly large number of unicode glyphs for drawing basic shapes.
.LINK
    https://xcss.org/glyphs/shapes
#>
#requires -Module Emoji
param(
# The unicode blocks that contain shape glyphs
[string[]]
$ShapeBlocks = @(    
    'block elements'
    'box drawing'
    'geometric shapes'
),

[Collections.IDictionary]
$ShapeFriendlyName = [Ordered]@{
    'block elements' = 'shapes-block'
    'box drawing' = 'shapes-box'
    'geometric shapes' = 'shapes-geometric'
}
)

# Make sure we're in the right place
Push-Location $PSScriptRoot

#region Output
if (Test-Path ../show.ps1) {
    ../show.ps1 -BlockName $ShapeBlocks -Command $MyInvocation.MyCommand -BlockFriendlyName $ShapeFriendlyName
} else {
    @(
        $ShapeBlocks
    ) | Sort-Object
}
#endregion Output

Pop-Location