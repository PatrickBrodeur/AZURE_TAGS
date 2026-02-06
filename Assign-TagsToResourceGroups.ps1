Connect-AzAccount



function Assign-TagsToResourceGroups {
    param (
        [string]$FileName
    )

    $RGListWithTags = Import-Csv -Path ".\$FileName"

    ForEach ($RG in $RGListWithTags) {
        $ResourceGroupName = $RG.ResourceGroupName
        $Tags = @{}

        ForEach ($Column in $RG.PSObject.Properties) {
            if ($Column.Name -ne "ResourceGroupName" -and $Column.Value -ne "") {
                $Tags[$Column.Name] = $Column.Value
            }
        }

        Set-AzResourceGroup -Name $ResourceGroupName -Tag $Tags
        Write-Host "Tags assigned to Resource Group: $ResourceGroupName"
    }

}

Assign-TagsToResourceGroups -FileName "Test-Tag-List.csv"


