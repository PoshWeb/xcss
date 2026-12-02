function Get-CssKeyframe {
    <#
    .SYNOPSIS
        Gets CSS Keyframes
    .DESCRIPTION
        Creates CSS Keyframes and an associated CSS class from a dictionary
    .EXAMPLE
        @{
            'blur-out' = 
                @{
                    from = @{
                        filter = "blur(0px)"
                    }
                    to = @{
                        filter = "blur(5px)"
                    }
                }
            'blur-in' = 
                @{
                    from = @{
                        filter = "blur(5px)"
                    }
                    to = @{
                        filter = "blur(0px)"
                    }
                }
        } | Get-CSSKeyframe
    .EXAMPLE
        # We can use `-OutputType` to get keyframes as json
        [Ordered]@{
            'blur-out' = 
                [Ordered]@{
                    from = @{filter = "blur(0px)"}
                    to = [Ordered]@{filter = "blur(5px)"}
                }
            'blur-in' = 
                [Ordered]@{
                    from = [Ordered]@{filter = "blur(5px)"}
                    to = [Ordered]@{filter = "blur(0px)"}
                }
        } | Get-CSSKeyframe -OutputType 'json'    
    .EXAMPLE
        # If we provide a single keyframe,
        # `-OutputType json` will return a list
        [Ordered]@{
            'blur-out' =
                [Ordered]@{
                    from = [Ordered]@{
                        filter = "blur(0px)"
                    }
                    to = [Ordered]@{
                        filter = "blur(5px)"
                    }
                }            
        } | Get-CSSKeyframe -OutputType 'json'
    .EXAMPLE
        # We can also provide keyframes using a percentage key
        [Ordered]@{
            'flipAndBack' = [Ordered]@{
                '0%,100%' = @{'transform'= 'rotateX(0deg)'}
                '50%' = @{'transform' = 'rotateX(180deg)'}
            }
        } | Get-CSSKeyFrame -OutputType css
    .EXAMPLE
        [Ordered]@{
            'flipAndBack' = [Ordered]@{
                '0%,100%' = [Ordered]@{
                    'transform'= 'rotateX(0deg)'
                }
                '50%' = [Ordered]@{
                    'transform' = 'rotateX(180deg)'
                }
            }
        } | Get-CSSKeyFrame -OutputType json
    #>
    [Alias('CSSKeyframe','CSS.Keyframe','Keyframes.css','Keyframes.json')]
    param(
    # Keyframes in nested hashtables or dictionaries up to two layers deep.
    # Each key will become the name of a keyframe and CSS class
    # Each nested key will be the from/to/percentage.
    # Each nested value should be a dictionary of css properties.  
    [Parameter(ValueFromPipeline)]
    [Collections.IDictionary]
    $Keyframe = [Ordered]@{},
    
    # The output type.
    # By default, this is CSS.
    # If json or javascript is provided,
    # will return the keyframes as arguments for `.animate`.
    # If more than one keyframe is supplied,
    # will return an object containing the animation steps
    [ValidateSet('css','json', 'javascript')]
    [string]
    $OutputType = 'css'
    )

    begin {        
        function keyframe.css {
            param([Collections.IDictionary]$keyframe)
            process {
                foreach ($keyframeName in $keyframe.Keys) {
                    $keyframeKeyframes = $keyframe[$keyframeName]
                    # By sorting the percentage keys, we can accept unordered
                    # hashtables and still have consistently ordered keys.
                    # Because `from` -lt `to`, this makes logical sense, too.
                    $sortedKeys = $keyframeKeyframes.Keys | Sort-Object
                    @(
                        "@keyframes $keyframeName {"
                                foreach ($percent in $sortedKeys) {
                                    "  $percent {"
                                    $props = $keyframeKeyframes[$percent]
                                    
                                    # Sort the keys as well                                    
                                    foreach ($prop in $props.Keys | Sort-Object) {
                                        $value = $props.$prop
                                        "    ${prop}: $value;"
                                    }
                                    "  }"
                                }
                        "}"
                        [Environment]::NewLine + 
                            ".$keyframeName { animation-name: $keyframeName; }"  +
                                [Environment]::NewLine
                    ) -join [Environment]::NewLine
                }
            }
        }

        function keyframe.animate {
            param([Collections.IDictionary]$keyframe)
            $animate = [Ordered]@{}            
            # To turn our keyframes into `animate` format
            # we need to convert the keys.
            foreach ($keyframeName in $keyframe.Keys) {
                # We will duplicate the values into an unsorted hashtable
                $unsorted = @{}                
                                                
                # for each key in the frame                
                foreach ($key in $keyframe[$keyframeName].keys) {
                    foreach ($part in 
                        # split it by ,and replace
                        $key -split ',' -replace 
                            # from/to with 0%/100%.
                            'from', '100%' -replace 'to', '0%' 
                    ) {
                        
                        $unsorted[(
                            $part -replace '%' -as [double]
                        )/100] = $key
                    }
                }
                # Then sort the keys as doubles
                $sortedKeys = @($unsorted.Keys | Sort-Object)
                
                # and put them in the animate keyframe in the correct order
                $animate[$keyframeName] = @(
                    foreach ($sortedKey in $sortedKeys) {
                        # Get the step at this point in the animation.
                        $keyStep = 
                            [Ordered]@{} +
                                $keyframe[$keyframeName][$unsorted[$sortedKey]]
                        # If the offset is not zero or one
                        if ($sortedKey -notin 0, 1) {
                            # add an offset property
                            $keyStep.offset = $sortedKey 
                        }
                        # and emit the step.
                        $keyStep
                    }
                )
            }
            $animate
        }

        function keyframe.json {
            param([Collections.IDictionary]$keyframe)
            $json = keyframe.animate $keyframe
            # If only one keyframe was provided
            if ($json.Count -eq 1) {
                # output just those keyframes
                ConvertTo-Json -InputObject $json[0] -Depth 4
            } else {
                # otherwise, output a collection of all keyframes.
                ConvertTo-Json -InputObject $json -Depth 4
            }            
        }

        $accumulate = [Collections.Queue]::new()
    }

    process {
        $accumulate.Enqueue($Keyframe)                
    }

    end {
        if ($outputType -in 'json', 'javascript') {            
            if ($accumulate.Count -eq 1) {
                keyframe.json $Keyframe
            } else {
                $allKeysframes = [Ordered]@{}
                foreach ($keyframe in $accumulate.ToArray()) {
                    $keyFrameName = $($Keyframe.Keys) -as [string]
                    $allKeysframes += keyframe.animate $keyframe                     
                }
                ConvertTo-Json -InputObject $allKeysframes -Depth 5
            }
            
        } else {
            foreach ($keyframe in $accumulate.ToArray()) {
                keyframe.css $Keyframe
            }            
        }
    }
}