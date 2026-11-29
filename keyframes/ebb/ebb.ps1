
<#
.SYNOPSIS
    xcss ebbs
.DESCRIPTION
    xcss ebb keyframes.
    
    These ebb the opacity between 75% and 100%.
#>

Push-Location $PSScriptRoot

$ColorOrder = @(
    '', 'foreground', 'background',
        'black', 'red', 'green', 'yellow', 'blue', 'purple', 'cyan', 'white',
            'brightBlack', 'brightRed', 'brightGreen', 'brightYellow', 'brightBlue', 'brightPurple', 'brightCyan', 'brightWhite'    
)


foreach ($color in $ColorOrder) {
    $keyframeName = "ebb$(if ($color -and $color -ne 'foreground') { "-$color" })"
    
    $ebb = [Ordered]@{
        $keyframeName = [Ordered]@{
            "0%, 100%" = [Ordered]@{
                "opacity" = 1
            }
            "50%" = [Ordered]@{
                "opacity" = .75
            }                
        }
    }
    if ($color) {
        $ebb.$keyframeName."0%, 100%".color = "var(--foreground)"
        $ebb.$keyframeName."50%".color = "var(--$color)"
    }
    $ebb |
        ConvertTo-Json -Depth 5 > "$keyframeName.json"
}    

Pop-Location
