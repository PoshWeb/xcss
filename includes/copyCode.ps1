<#
.SYNOPSIS
    Includes a CopyCode button
.DESCRIPTION
    Includes a copy-to-clipboard near all code blocks.
#>
[OutputType('text/html')]
param()
"<style>.copy-button { float: right; }</style>"
"
<script type='module'>
function clipElement(element) {
    if (element.innerText) {
        navigator.clipboard.writeText(element.innerText)
    }    
}
    
document.querySelectorAll('pre > code').forEach(element => {
    const copyCodeButton = document.createElement('div')
    copyCodeButton.classList.add('copy-button')
    copyCodeButton.onclick = clipElement(element);
    copyCodeButton.innerHTML = ``$(
        /_includes/featherIcon -Icon 'clipboard'
    )``
    element.parentNode.prepend(copyCodeButton)
});
</script>
"