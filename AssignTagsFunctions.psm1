
<#
.FUNCTION New-TagsToResourceGroupsAssignment
.SYNOPSIS
    Imports tags from CSV and applies them to Azure Resource Groups.

.DESCRIPTION
    Reads a CSV file containing ResourceGroupName and tag columns.
    Assigns all non-empty tag values to the corresponding Resource Groups.

.PARAMETER FileName
    Name of the CSV file containing Resource Group names and tags.
    Expected format: ResourceGroupName, Tag1, Tag2, etc.
    Located in the current script directory.
#>
function New-TagsToResourceGroupsAssignment {
    param (
        [Parameter(Mandatory = $true, HelpMessage = "CSV file name containing resource groups and tags")]
        [string]$FileName
    )

    
    # Import CSV data containing Resource Groups and their tags
    $RGListWithTags = Import-Csv -Path ".\$FileName"

    # Process each Resource Group
    ForEach ($RG in $RGListWithTags) {
        $ResourceGroupName = $RG.ResourceGroupName
        $Tags = @{}

        # Extract all tag key-value pairs, excluding the ResourceGroupName column and empty values
        ForEach ($Column in $RG.PSObject.Properties) {
            if ($Column.Name -ne "ResourceGroupName" -and $Column.Value -ne "") {
                $Tags[$Column.Name] = $Column.Value
            }
        }

        # Apply tags to the Azure Resource Group
        Set-AzResourceGroup -Name $ResourceGroupName -Tag $Tags
        Write-Host "✓ Tags assigned to Resource Group: $ResourceGroupName" -ForegroundColor Green
    }

}




<#
.FUNCTION Add-TagsToResources
.SYNOPSIS
    Applies tags from a Resource Group to all resources within that group.

.DESCRIPTION
    Retrieves all resources in a specified Resource Group and applies
    the provided tags to each resource. Overwrites existing resource tags with new values.

.PARAMETER ResourceGroupName
    The name of the Azure Resource Group containing the resources to tag.

.PARAMETER TagsToAdd
    A hashtable of tag key-value pairs to apply to the resources.
    Example: @{Environment="Production"; Owner="TeamA"}
#>
function Set-TagsToResourcesOfResourceGroup {
    param (
        [Parameter(Mandatory = $true, HelpMessage = "Name of the Resource Group")]
        [string]$ResourceGroupName,
        [Parameter(Mandatory = $true, HelpMessage = "Hashtable of tags to apply")]
        [hashtable]$TagsToAdd,
        [bool]$MergeWithExistingTags = $false
    )

    # Retrieve all resources in the specified Resource Group
    $Resources = Get-AzResource -ResourceGroupName $ResourceGroupName

    # Apply tags to each resource BE CAREFULL, this will overwrite existing tags on the resource with the new tags provided
    ForEach ($Resource in $Resources) {
        # If $MergeWithExistingTags is true, merge existing resource tags with the new tags from the Resource Group (new tags override existing ones). Otherwise, overwrite all tags on the resource with the new tags from the Resource Group.
        if ($MergeWithExistingTags) {

            $existingTags = (Get-AzResource -ResourceId $Resource.ResourceId).Tags
            if ($null -eq $existingTags) { $existingTags = @{} }
            $mergedTags = @{}
            foreach ($k in $existingTags.Keys) { $mergedTags[$k] = $existingTags[$k] }
            foreach ($k in $tagsToAdd.Keys) { $mergedTags[$k] = $tagsToAdd[$k] }
            Set-AzResource -ResourceId $Resource.ResourceId -Tag $mergedTags -Force
        } else {
            Set-AzResource -ResourceId $Resource.ResourceId -Tag $tagsToAdd -Force
        }
        Write-Host "✓ Tags added to Resource: $($Resource.Name) in Resource Group: $ResourceGroupName" -ForegroundColor Green
    }
}



<#
.FUNCTION Add-TagsToResourcesOfResourceGroup
.SYNOPSIS
    Applies tags from a Resource Group to all resources within that group.
.DESCRIPTION
    Retrieves all resources in a specified Resource Group and applies the tags from the Resource Group to each resource. Overwrites existing resource tags with the new values from the Resource Group.
.PARAMETER ResourceGroupName
    The name of the Azure Resource Group containing the resources to tag.
#> 
function Set-TagsToResourcesOfResourceGroup {
    param (
        [Parameter(Mandatory = $true, HelpMessage = "Name of the Resource Group")]
        [string]$ResourceGroupName,
        [bool]$MergeWithExistingTags = $false
    )

    # Retrieve all resources in the specified Resource Group
    $Resources = Get-AzResource -ResourceGroupName $ResourceGroupName
    $tagsToAdd = Get-AzResourceGroup -ResourceGroupName $ResourceGroupName | Select-Object -ExpandProperty Tags

    # Apply tags to each resource BE CAREFULL, this will overwrite existing tags on the resource with the new tags provided
    ForEach ($Resource in $Resources) {
        # If $MergeWithExistingTags is true, merge existing resource tags with the new tags from the Resource Group (new tags override existing ones). Otherwise, overwrite all tags on the resource with the new tags from the Resource Group.
        if ($MergeWithExistingTags) {

            $existingTags = (Get-AzResource -ResourceId $Resource.ResourceId).Tags
            if ($null -eq $existingTags) { $existingTags = @{} }
            $mergedTags = @{}
            foreach ($k in $existingTags.Keys) { $mergedTags[$k] = $existingTags[$k] }
            foreach ($k in $tagsToAdd.Keys) { $mergedTags[$k] = $tagsToAdd[$k] }
            Set-AzResource -ResourceId $Resource.ResourceId -Tag $mergedTags -Force
        } else {
            Set-AzResource -ResourceId $Resource.ResourceId -Tag $tagsToAdd -Force
        }
        Write-Host "✓ Tags added to Resource: $($Resource.Name) in Resource Group: $ResourceGroupName" -ForegroundColor Green
    }
}


