#region Intro

@"
# xcss 

## So much style to share


---

"@

$total = 0

#endregion Intro

#region Palettes
$palettes = Import-Csv ./palettes/all.csv

@"

## xcss palettes

Finding a color palette can be hard.

With [$($palettes.Count) palettes to pick from](palettes), the hardest part might be choosing.
"@

$total += $palettes.Count
#endregion Palettes



#region Keyframes
$keyframes = Get-ChildItem ./keyframes -Filter *.css -File -Recurse |
    Where-Object Name -ne 'all.css' 

$total += $keyframes.Count
@"

## xcss keyframes

Animations can be annoying (and even more annoying to make).  


They can also bring a lot of life to little parts of a page, if used sparingly.

xcss has [$($keyframes.Count) keyframes](keyframes) to help you animate anything.

"@
#endregion Keyframes


#region Shapes

$shapeFiles = Get-ChildItem ./shapes -Recurse -Filter *.svg

@"

## xcss shapes

Sometimes we just want a shape or two to use.

xcss has [$($shapeFiles.Count) shapes](shapes) you can use to spruce up a site.

"@

$total += $shapeFiles.Count
#endregion Shapes

#region Glyphs
$glyphCount = @(Get-ChildItem ./glyphs -Recurse -Filter *.csv |
    Where-Object Name -ne 'blocks.csv' |
    Import-Csv).Count

@"

## xcss glyphs

There are a great number of glyphs.

Most modern fonts contain tens of thousands of glyphs, 


xcss includes [$($glyphCount) glyphs](glyphs) you can easily use.
"@

$total += $glyphCount

#endregion Glyphs

#region Totals
@"

### So Much Style to Share

xcss contains $($total) examples you can feel free to drop into your site.

"@
#endregion Totals

#region xcss info

@"

## xcss info

At first it started small.  I was tinkering with tags.

Just a bit of HTML, a bit of CSS, a bit of JavaScript.

Then I met PowerShell, and started generating code with scripts.

Then it got a bit excessive.

Once you start generating code, two things happen very quickly:

* You can make more code more quickly.
* You end up with a lot of code.

This excess code inspired me to create a place to collect it all and give it away.

One domain purchase and a little bit of dev time later, and here we are.

xcss is a pretty large web dev "framework" made up of very small parts.

The air quotes are intentional.  While you can include all of xcss into a page, that would be a bit excessive.

Instead, what this "framework" provides is a lot of little files that are made easy to include and understand.

The goal here is to be simply and logically organized, so that it's easy to find the perfect part out of thousands available to you.

Feel free to download any files here or reference any of them in your site.

Everything here is under [MIT License](https://xcss.org/LICENSE).

If referencing files, for the good of GitHub, please use a CDN.

Please don't hestitate to [file an issue](https://github.com/PowerShellWeb/xcss/issues) if you find anything missing or wrong.

If you're web designer or developer, please consider [contributing](https://xcss.org/contributing).

"@

#endregion xcss info