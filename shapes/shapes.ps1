<#
.SYNOPSIS
    shapes
.DESCRIPTION
    xcss shapes
.NOTES
    ### xcss shapes    
        
    There are an infinite number of shapes in the universe.
#>
param()

Push-Location $PSScriptRoot

$svgFiles = Get-ChildItem -Filter *.svg  -Recurse -File 
$grouped = Get-ChildItem -Filter *.svg  -Recurse -File | Group-Object  {$_.Directory.Name }

"<h3>$($svgFiles.Count) shapes</h3>"

"<h2>So many shapes to share</h2>"

"
<details id='using-shapes'>
<summary>Using Shapes</summary>
$(
'
These shapes are a collection of `svg` files, or scalable vector graphics.

SVG is HTML, so you can use any of these graphics directly in your page.

You can do this in many ways:

* Placing them inline (recommended)
* Using the SVG element [`<use>`](https://developer.mozilla.org/en-US/docs/Web/SVG/Reference/Element/use)
* As the `href` of a SVG [`<image>`](https://developer.mozilla.org/en-US/docs/Web/SVG/Reference/Element/image)
* As the base for a SVG [`<pattern>`](https://developer.mozilla.org/en-US/docs/Web/SVG/Reference/Element/pattern)
* As the content a SVG [`<symbol>`](https://developer.mozilla.org/en-US/docs/Web/SVG/Reference/Element/symbol)
* As a SVG mask [`<mask>`](https://developer.mozilla.org/en-US/docs/Web/SVG/Reference/Element/mask)
* Using the HTML [`<img>`](https://developer.mozilla.org/en-US/docs/Web/HTML/Reference/Elements/img)

Inline use is recommended, as it can be easily customized or colorized with CSS.
' | ConvertFrom-Markdown | Select-Object -Expand Html
)

</details>
"


"<details id='shape-counts' open>"
"<summary>Shapes</summary>"
"<ul>"
foreach ($svgGroup in $grouped) {
    "<li><a href='/shapes/$($svgGroup.Name)'>$($svgGroup.Count) $($svgGroup.Name)</a></li>"
}
"</ul>"
"</details>"

Pop-Location