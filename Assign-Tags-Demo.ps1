
# Authentication - Connect to Azure with current context
Connect-AzAccount

# Import the module containing the tag assignment functions
Import-Module .\AssignTagsFunctions.psm1



# ======================================================================
# EXAMPLE: Assign tags to Resource Groups based on the CSV file using New-TagsToResourceGroupsAssignment
# ======================================================================

# Assign tags to Resource Groups based on the CSV file
New-TagsToResourceGroupsAssignment -FileName "Test-Tag-List.csv"




# ======================================================================
# EXAMPLE: Apply tags of resources group to resources in the specific Resource Group unsing Add-RGTagsToResourcesOfResourceGroup
#  (Like inheriting tags from Resource Group to resources)
# ======================================================================

# Apply Resource Group tags to all resources within the group, merging with existing tags
Set-RGTagsToResourcesOfResourceGroup -ResourceGroupName "jrv_boomiatom_test" -MergeWithExistingTags $true




# ======================================================================
# EXAMPLE: Apply new tags to resources in a specific Resource Group unsing Add-TagsToResourcesOfResourceGroup
# It allows to specify tags instead of applying the Resource Group tags, and also to control whether to merge with existing tags or overwrite them.
# ======================================================================


# Step 1: Define the tags to apply to resources
$TagsToAdd = @{
    Task="Test VM for Boomi Atom"
    Owner="TeamA"
    Type="Test"
}

# Step 2: Apply the defined tags to all resources in the specified Resource Group, merging with existing tags
Set-TagsToResourcesOfResourceGroup -ResourceGroupName "jrv_boomiatom_test" -TagsToAdd $TagsToAdd -MergeWithExistingTags $true


