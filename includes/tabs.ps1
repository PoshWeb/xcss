<#
.SYNOPSIS
    Tabs!
.DESCRIPTION
    Generates a pure CSS tab control
.NOTES
    The header will be escaped, the content will not be.

    Inspired by https://css-tricks.com/pure-css-tabs-with-details-grid-and-subgrid/
.EXAMPLE
    ./tabs.ps1 ([Ordered]@{"Thing 1" = "Thing 1";"Thing 2" = "Thing 2"})
.LINK

.LINK
    https://css-tricks.com/pure-css-tabs-with-details-grid-and-subgrid/
#>
[OutputType("text/html")]
param(
[Collections.IDictionary]
$Tabs = [Ordered]@{},

[string]
$TabName = 'tabs'
)

# If there are no tabs, there are no tabs
if (-not $Tabs.Count) {
    return
}

$style = @"
.tab-grid {
    display: grid;
    grid-template-columns: repeat($($Tabs.Count), 1fr);
    grid-template-rows: auto 1fr;
    column-gap: 1rem;

    details {
        display: grid;
        grid-column: 1 / -1;
        grid-row: 1 / span $($tabs.Count - 1);
        grid-template-columns: subgrid;
        grid-template-rows: subgrid;

        summary {
            grid-column: var(--n) / span 1;
            grid-row: 1;
            display: grid;
            place-items: center;
            padding: 1rem;    
            cursor: pointer;
            z-index: 1;
        }

        details[open] :is(summary, .summary) {
            font-weight: bold;
        }        
    }   
        
    details::details-content {
        grid-row: 2;
        grid-column: 1 / -1;
        padding: 1rem;
    }

    details:not([open])::details-content {
        display: none;
    }
}

@media screen and (width < 40em) {
    summary, details::details-content {
        padding: .5rem;
    }
}
"@

"<style>$style</style>"
"<div class='tab-grid'>"
$n = 0
foreach ($tab in $tabs.Keys) {
    $n++
@"
    <details name="$TabName" style="--n: $n"$(if ($n -eq 1) { ' open' })>
        <summary>$([Web.HttpUtility]::HtmlEncode($tab))</summary>
        $(
            @(foreach ($item in $tabs[$tab]) {
                $item.ToString()
            }) -join [Environment]::NewLine
        )
    </details>  
"@
}
"</div>"