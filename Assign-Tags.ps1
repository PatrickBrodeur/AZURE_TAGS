<#
.SYNOPSIS
    Assigns Azure tags to resource groups and their resources from a CSV file.

.DESCRIPTION
    This script provides functions to:
    1. Assign tags to Azure Resource Groups by reading from a CSV file
    2. Apply Resource Group tags to individual resources within those groups

.NOTES
    Author: Patrick Brodeur + Azure Automation Team
    Date: 2026-02-06
    Prerequisites: 
    - Azure PowerShell Module (Az.Accounts, Az.Resources)
    - Azure subscription access
    - CSV file with ResourceGroupName and tag columns

.EXAMPLE
    New-TagsToResourceGroupsAssignment -FileName "Test-Tag-List.csv"
    Add-TagsToResources -ResourceGroupName "my-rg" -TagsToAdd @{Environment="Prod"; Owner="Team"}
#>

# Authentication - Connect to Azure with current context
Connect-AzAccount

# Import the module containing the tag assignment functions
Import-Module .\AssignTagsFunctions.psm1




# Assign tags to Resource Groups based on the CSV file
New-TagsToResourceGroupsAssignment -FileName "Test-Tag-List.csv"


######




# ======================================================================
# EXAMPLE: Apply tags to resources in a specific Resource Group
# ======================================================================
# Scenario: Apply tags from Resource Group to all resources within it

# Step 1: Retrieve the tags assigned to the Resource Group
$RGTagsList = Get-AzResourceGroup -ResourceGroupName "jrv_boomiatom_test" | Select-Object -ExpandProperty Tags

# Step 2: Apply these tags to all resources in the Resource Group
Add-TagsToResourcesOfResourceGroup -ResourceGroupName "jrv_boomiatom_test" -TagsToAdd $RGTagsList 




