



    # Apply tags to each resource: merge resource group's tags with existing resource tags (group tags override)
    ForEach ($Resource in $Resources) {
        $existingTags = (Get-AzResource -ResourceId $Resource.ResourceId).Tags
        if ($null -eq $existingTags) { $existingTags = @{} }

        $mergedTags = @{}
        foreach ($k in $existingTags.Keys) { $mergedTags[$k] = $existingTags[$k] }
        foreach ($k in $tagsToAdd.Keys) { $mergedTags[$k] = $tagsToAdd[$k] }

        Set-AzResource -ResourceId $Resource.ResourceId -Tag $mergedTags -Force
        Write-Host "✓ Tags merged to Resource: $($Resource.Name) in Resource Group: $ResourceGroupName" -ForegroundColor Green
    }
