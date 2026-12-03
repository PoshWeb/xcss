<#
.SYNOPSIS
    View Source
.DESCRIPTION
    Includes the source code of a command.

    If the command is a ScriptBlock or CommandInfo, 
    the language will automatically be set to PowerShell.
.EXAMPLE
    /includes/viewSource
.EXAMPLE
    /includes/viewSource
#>
[Alias('/includes/viewSource','_/includes/viewSource')]
param(
# The command we will view
$Command,

# The language used by the code.
[string]
$Language,

# The id for the source viewer
[string]
$id = 'view-source',

# The `<summary>`
[string]
$Summary = 'View Source',

# If set, the `<details>` will be open.
[switch]
$Open
)

$SourceCode = 
    if ($command.ScriptBlock -is [ScriptBlock]) {
        "$($Command.ScriptBlock)"
        $language = 'powershell'
    } 
    elseif ($command -is [ScriptBlock]) {
        $language = 'powershell'
    }
    else {
        "$Command"
    }

# If no source code was provided, return
if (-not $SourceCode) {
    return    
}

#region View Source
"<details id='$id'$(if ($open) { " open=''"})>"
"<summary>$([Web.HttpUtility]::htmlencode($Summary))</summary>"
"<pre><code class='$(
    @(
        if ($Language) { "language-$language" }
        
    ) -join ' '
)'>"
[Web.HttpUtility]::HtmlEncode("$sourceCode")
"</code></pre>"
"</details>"
#endregion View Source