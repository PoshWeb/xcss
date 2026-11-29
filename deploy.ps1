# To deploy the site, we just need to build it.

Install-Module Turtle, Emoji -Scope CurrentUser -Force

Import-Module Turtle, Emoji -PassThru

Import-Module ./xcss.psd1

. ./build.ps1
