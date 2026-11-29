# To deploy the site, we just need to build it.

# We just have to install and import some modules first
Install-Module Turtle, Emoji -Scope CurrentUser -Force
Import-Module Turtle, Emoji -PassThru

# Including this module
Import-Module ./xcss.psd1

. ./build.ps1

# Make our readme our index.
Copy-Item ./README.html ./index.html