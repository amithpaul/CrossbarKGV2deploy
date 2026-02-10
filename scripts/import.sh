#!/bin/bash
set -e

# --- DIAGNOSTIC SECTION ---
echo "========================================================"
echo "DEBUG: Listing top 10 files in /import directory:"
ls -1 /import | head -n 10
echo "--------------------------------------------------------"
echo "DEBUG: Testing pattern match for 'BiologicalProcess':"
# Check what 'part' files actually exist
SAMPLE=$(find /import -name "BiologicalProcess-part*" | head -n 3)
if [ -z "$SAMPLE" ]; then
    echo "ERROR: No files found matching 'BiologicalProcess-part*'"
    echo "       Please check if your files are in a subfolder!"
    echo "       Listing all subdirectories:"
    find /import -maxdepth 2 -type d
else
    echo "SUCCESS: Found candidate files:"
    echo "$SAMPLE"
fi
echo "========================================================"
# ---------------------------

# Helper function
get_files() {
    local header=$1
    local pattern=$2

    # RELAXED PATTERN MATCHING:
    # We search for $pattern but fallback to just *part* if needed to catch _ vs . issues
    # We use 'find' to be more robust than 'ls'

    # Try to find files matching the specific pattern (e.g. "part.*")
    local files=$(find /import -maxdepth 1 -name "$pattern" | sort)

    # If empty, try a looser match (just "*part*")
    if [ -z "$files" ]; then
        files=$(find /import -maxdepth 1 -name "${pattern/part.*/part*}*" | grep -v "header.csv" | sort)
    fi

    # Format for Neo4j (comma separated)
    local parts=$(echo "$files" | tr '\n' ',' | sed 's/,$//')

    if [ -z "$parts" ]; then
        # If still empty, return header only (this causes the 0 nodes issue, but prevents crashing)
        echo "/import/$header"
    else
        echo "/import/$header,$parts"
    fi
}

echo "Starting Neo4j Import..."

neo4j-admin import \
    --database=neo4j \
    --force \
    --delimiter="\t" \
    --array-delimiter="|" \
    --quote="'" \
    --skip-bad-relationships=true \
    --skip-duplicate-nodes=true \
    --bad-tolerance=10000000 \
    --max-memory=2G \
    --nodes=$(get_files "BiologicalProcess-header.csv" "BiologicalProcess-part.*") \
    --nodes=$(get_files "ProteinDomain-header.csv" "ProteinDomain-part.*") \
    --nodes=$(get_files "SideEffect-header.csv" "SideEffect-part.*") \
    --nodes=$(get_files "Compound-header.csv" "Compound-part.*") \
    --nodes=$(get_files "Gene-header.csv" "Gene-part.*") \
    --nodes=$(get_files "Pathway-header.csv" "Pathway-part.*") \
    --nodes=$(get_files "Protein-header.csv" "Protein-part.*") \
    --nodes=$(get_files "Drug-header.csv" "Drug-part.*") \
    --nodes=$(get_files "Phenotype-header.csv" "Phenotype-part.*") \
    --nodes=$(get_files "MolecularFunction-header.csv" "MolecularFunction-part.*") \
    --nodes=$(get_files "OrganismTaxon-header.csv" "OrganismTaxon-part.*") \
    --nodes=$(get_files "Disease-header.csv" "Disease-part.*") \
    --nodes=$(get_files "EcNumber-header.csv" "EcNumber-part.*") \
    --nodes=$(get_files "CellularComponent-header.csv" "CellularComponent-part.*") \
    --relationships=$(get_files "Cellular_component_part_of_cellular_component.CellularComponentToCellularComponentAssociation-header.csv" "Cellular_component_part_of_cellular_component.CellularComponentToCellularComponentAssociation-part.*") \
    --relationships=$(get_files "Drug_targets_protein-header.csv" "Drug_targets_protein-part.*") \
    --relationships=$(get_files "Protein_enables_molecular_function.ProteinToMolecularFunctionAssociation-header.csv" "Protein_enables_molecular_function.ProteinToMolecularFunctionAssociation-part.*") \
    --relationships=$(get_files "Biological_process_negatively_regulates_biological_process.BiologicalProcessToBiologicalProcessAssociation-header.csv" "Biological_process_negatively_regulates_biological_process.BiologicalProcessToBiologicalProcessAssociation-part.*") \
    --relationships=$(get_files "Biological_process_is_a_biological_process.BiologicalProcessToBiologicalProcessAssociation-header.csv" "Biological_process_is_a_biological_process.BiologicalProcessToBiologicalProcessAssociation-part.*") \
    --relationships=$(get_files "Protein_catalyzes_ec_number-header.csv" "Protein_catalyzes_ec_number-part.*") \
    --relationships=$(get_files "Protein_involved_in_biological_process-header.csv" "Protein_involved_in_biological_process-part.*") \
    --relationships=$(get_files "Molecular_function_part_of_molecular_function.MolecularFunctionToMolecularFunctionAssociation-header.csv" "Molecular_function_part_of_molecular_function.MolecularFunctionToMolecularFunctionAssociation-part.*") \
    --relationships=$(get_files "Gene_regulates_gene-header.csv" "Gene_regulates_gene-part.*") \
    --relationships=$(get_files "Protein_interacts_with_protein-header.csv" "Protein_interacts_with_protein-part.*") \
    --relationships=$(get_files "Phenotype_is_associated_with_disease-header.csv" "Phenotype_is_associated_with_disease-part.*") \
    --relationships=$(get_files "Ec_number_is_a_ec_number-header.csv" "Ec_number_is_a_ec_number-part.*") \
    --relationships=$(get_files "Gene_encodes_protein-header.csv" "Gene_encodes_protein-part.*") \
    --relationships=$(get_files "Protein_is_active_in_cellular_component.ProteinToCellularComponentAssociation-header.csv" "Protein_is_active_in_cellular_component.ProteinToCellularComponentAssociation-part.*") \
    --relationships=$(get_files "Drug_has_side_effect-header.csv" "Drug_has_side_effect-part.*") \
    --relationships=$(get_files "Cellular_component_is_a_cellular_component.CellularComponentToCellularComponentAssociation-header.csv" "Cellular_component_is_a_cellular_component.CellularComponentToCellularComponentAssociation-part.*") \
    --relationships=$(get_files "Gene_is_related_to_disease-header.csv" "Gene_is_related_to_disease-part.*") \
    --relationships=$(get_files "Protein_domain_enables_molecular_function-header.csv" "Protein_domain_enables_molecular_function-part.*") \
    --relationships=$(get_files "Pathway_is_part_of_pathway.PathwayToPathwayAssociation-header.csv" "Pathway_is_part_of_pathway.PathwayToPathwayAssociation-part.*") \
    --relationships=$(get_files "Compound_targets_protein-header.csv" "Compound_targets_protein-part.*") \
    --relationships=$(get_files "Biological_process_positively_regulates_molecular_function.BiologicalProcessToMolecularFunctionAssociation-header.csv" "Biological_process_positively_regulates_molecular_function.BiologicalProcessToMolecularFunctionAssociation-part.*") \
    --relationships=$(get_files "Side_effect_is_a_side_effect-header.csv" "Side_effect_is_a_side_effect-part.*") \
    --relationships=$(get_files "Drug_interacts_with_drug-header.csv" "Drug_interacts_with_drug-part.*") \
    --relationships=$(get_files "Drug_upregulates_gene.DrugToGeneAssociation-header.csv" "Drug_upregulates_gene.DrugToGeneAssociation-part.*") \
    --relationships=$(get_files "Gene_is_orthologous_with_gene-header.csv" "Gene_is_orthologous_with_gene-part.*") \
    --relationships=$(get_files "Pathway_participates_pathway-header.csv" "Pathway_participates_pathway-part.*") \
    --relationships=$(get_files "Pathway_is_ortholog_to_pathway-header.csv" "Pathway_is_ortholog_to_pathway-part.*") \
    --relationships=$(get_files "Organism_causes_disease-header.csv" "Organism_causes_disease-part.*") \
    --relationships=$(get_files "Protein_part_of_cellular_component.ProteinToCellularComponentAssociation-header.csv" "Protein_part_of_cellular_component.ProteinToCellularComponentAssociation-part.*") \
    --relationships=$(get_files "Disease_is_a_disease-header.csv" "Disease_is_a_disease-part.*") \
    --relationships=$(get_files "Disease_is_comorbid_with_disease-header.csv" "Disease_is_comorbid_with_disease-part.*") \
    --relationships=$(get_files "Molecular_function_is_a_molecular_function.MolecularFunctionToMolecularFunctionAssociation-header.csv" "Molecular_function_is_a_molecular_function.MolecularFunctionToMolecularFunctionAssociation-part.*") \
    --relationships=$(get_files "Biological_process_negatively_regulates_molecular_function.BiologicalProcessToMolecularFunctionAssociation-header.csv" "Biological_process_negatively_regulates_molecular_function.BiologicalProcessToMolecularFunctionAssociation-part.*") \
    --relationships=$(get_files "Disease_is_associated_with_disease-header.csv" "Disease_is_associated_with_disease-part.*") \
    --relationships=$(get_files "Biological_process_part_of_biological_process.BiologicalProcessToBiologicalProcessAssociation-header.csv" "Biological_process_part_of_biological_process.BiologicalProcessToBiologicalProcessAssociation-part.*") \
    --relationships=$(get_files "Protein_located_in_cellular_component.ProteinToCellularComponentAssociation-header.csv" "Protein_located_in_cellular_component.ProteinToCellularComponentAssociation-part.*") \
    --relationships=$(get_files "Pathway_is_equivalent_to_pathway.PathwayToPathwayAssociation-header.csv" "Pathway_is_equivalent_to_pathway.PathwayToPathwayAssociation-part.*") \
    --relationships=$(get_files "Biological_process_positively_regulates_biological_process.BiologicalProcessToBiologicalProcessAssociation-header.csv" "Biological_process_positively_regulates_biological_process.BiologicalProcessToBiologicalProcessAssociation-part.*") \
    --relationships=$(get_files "Protein_domain_involved_in_biological_process-header.csv" "Protein_domain_involved_in_biological_process-part.*") \
    --relationships=$(get_files "Molecular_function_negatively_regulates_molecular_function.MolecularFunctionToMolecularFunctionAssociation-header.csv" "Molecular_function_negatively_regulates_molecular_function.MolecularFunctionToMolecularFunctionAssociation-part.*") \
    --relationships=$(get_files "Protein_has_domain-header.csv" "Protein_has_domain-part.*") \
    --relationships=$(get_files "Protein_domain_located_in_cellular_component-header.csv" "Protein_domain_located_in_cellular_component-part.*") \
    --relationships=$(get_files "Protein_is_associated_with_phenotype-header.csv" "Protein_is_associated_with_phenotype-part.*") \
    --relationships=$(get_files "Disease_modulates_pathway-header.csv" "Disease_modulates_pathway-part.*") \
    --relationships=$(get_files "Drug_has_target_in_pathway-header.csv" "Drug_has_target_in_pathway-part.*") \
    --relationships=$(get_files "Molecular_function_positively_regulates_molecular_function.MolecularFunctionToMolecularFunctionAssociation-header.csv" "Molecular_function_positively_regulates_molecular_function.MolecularFunctionToMolecularFunctionAssociation-part.*") \
    --relationships=$(get_files "Disease_is_treated_by_drug-header.csv" "Disease_is_treated_by_drug-part.*") \
    --relationships=$(get_files "Phenotype_is_a_phenotype-header.csv" "Phenotype_is_a_phenotype-part.*") \
    --relationships=$(get_files "Drug_downregulates_gene.DrugToGeneAssociation-header.csv" "Drug_downregulates_gene.DrugToGeneAssociation-part.*") \
    --relationships=$(get_files "Protein_belongs_to_organism-header.csv" "Protein_belongs_to_organism-part.*") \
    --relationships=$(get_files "Protein_contributes_to_molecular_function.ProteinToMolecularFunctionAssociation-header.csv" "Protein_contributes_to_molecular_function.ProteinToMolecularFunctionAssociation-part.*") \
    --relationships=$(get_files "Protein_take_part_in_pathway-header.csv" "Protein_take_part_in_pathway-part.*")

chown -R neo4j:neo4j /data
echo "Import Complete."