## Customize Makefile settings for ak-ontology
## 
## If you need to customize your Makefile, make
## changes here rather than in the main Makefile

clean_exports:
	rm -rf exports

all_exports: exports/Geolocations.csv exports/OBI_tissues.csv exports/MHCRestriction.csv exports/ONTIE_organisms.csv exports/TaxonomicSpecies.csv exports/ONTIE_Diseases.csv exports/BiomedicalInvestigations.csv exports/Cells.csv exports/Diseases.csv exports/PhenotypeAndTraits.csv exports/Units.csv exports/UberAnatomy.csv

exports/:
	mkdir -p $@

exports/CL.tsv: imports/CL_import.owl | exports/
	$(ROBOT) extract \
	--input $< \
	--method MIREOT \
	--branch-from-term CL:0000542 \
	export \
	--header 'ID|Label|SubClassOf [ID]' \
	--entity-select NAMED \
	--sort ID \
	--export $@

exports/Cells.csv exports/Cells_parent.csv: exports/CL.tsv
	python3 ../scripts/ontology_table_transform.py exports/CL.tsv Cells

exports/DOID.tsv: imports/DOID_import.owl | exports/
	$(ROBOT) extract \
	--input $< \
	--method MIREOT \
	--branch-from-term DOID:4 \
	export \
	--header 'ID|Label|SubClassOf [ID]' \
	--entity-select NAMED \
	--sort ID \
	--export $@

exports/Diseases.csv export/Diseases_parent.csv: exports/DOID.tsv
	python3 ../scripts/ontology_table_transform.py exports/DOID.tsv Diseases

exports/PATO.tsv: imports/PATO_import.owl | exports/
	$(ROBOT) extract \
	--input $< \
	--method MIREOT \
	--branch-from-term PATO:0020000 \
	export \
	--header 'ID|Label|SubClassOf [ID]' \
	--entity-select NAMED \
	--sort ID \
	--export $@

exports/PhenotypeAndTraits.csv exports/PhenotypeAndTraits_parent.csv: exports/PATO.tsv
	python3 ../scripts/ontology_table_transform.py exports/PATO.tsv PhenotypeAndTraits

exports/UO.tsv: imports/UO_import.owl | exports/
	$(ROBOT) extract \
	--input $< \
	--method MIREOT \
	--branch-from-term UO:0000000 \
	export \
	--header 'ID|Label|SubClassOf [ID]' \
	--entity-select NAMED \
	--sort ID \
	--export $@

exports/Units.csv exports/Units_parent.csv: exports/UO.tsv
	python3 ../scripts/ontology_table_transform.py exports/UO.tsv Units

exports/UBERON.tsv: imports/UBERON_import.owl | exports/
	$(ROBOT) extract \
	--input $< \
	--method MIREOT \
	--branch-from-term UBERON:0001062 \
	export \
	--header 'ID|Label|SubClassOf [ID]' \
	--entity-select NAMED \
	--sort ID \
	--export $@

exports/UberAnatomy.csv exports/UberAnatomy_parent.csv: exports/UBERON.tsv
	python3 ../scripts/ontology_table_transform.py exports/UBERON.tsv UberAnatomy

exports/OBI.tsv: imports/OBI_import.owl | exports/
	$(ROBOT) export \
	--input $< \
	--header 'ID|Label|SubClassOf [ID]' \
	--entity-select NAMED \
	--sort ID \
	--export $@

exports/BiomedicalInvestigations.csv exports/BiomedicalInvestigations_parents.csv: exports/OBI.tsv
	python3 ../scripts/ontology_table_transform.py exports/OBI.tsv BiomedicalInvestigations

exports/OBI_tissues.tsv: imports/OBI_import.owl | exports/
	$(ROBOT) extract \
	--input $< \
	--method MIREOT \
	--branch-from-term http://purl.obolibrary.org/obo/OBI_0100051 \
	export \
	--header 'ID|Label|SubClassOf [ID]' \
	--entity-select NAMED \
	--sort ID \
	--export $@

exports/OBI_tissues.csv exports/OBI_tissues_parent.csv: exports/OBI_tissues.tsv
	python3 ../scripts/ontology_table_transform.py exports/OBI_tissues.tsv OBI_tissues

exports/ONTIE.tsv: mirror/ONTIE.owl | exports/
	$(ROBOT) extract \
	--input $< \
	--method MIREOT \
	--branch-from-term https://ontology.iedb.org/ontology/ONTIE_0003543 \
	export \
	--header 'ID|Label|SubClassOf [ID]' \
	--entity-select NAMED \
	--sort ID \
	--export $@

exports/ONTIE_Diseases.csv exports/ONTIE_Diseases_parent.csv: exports/ONTIE.tsv
	python3 ../scripts/ontology_table_transform.py exports/ONTIE.tsv ONTIE_Diseases

exports/MRO.tsv: imports/MRO_import.owl | exports/
	$(ROBOT) export \
	--input $< \
	--header 'ID|Label|SubClassOf [ID]' \
	--entity-select NAMED \
	--sort ID \
	--export $@

exports/MHCRestriction.csv exports/MHCRestriction_parent.csv: exports/MRO.tsv
	python3 ../scripts/ontology_table_transform.py exports/MRO.tsv MHCRestriction

# BUG: Handle NCBITaxon manually right now
.PHONY: mirror-NCBITaxon
.PRECIOUS: $(MIRRORDIR)/NCBITaxon.owl
mirror-NCBITaxon: | $(TMPDIR)
	curl -L $(OBOBASE)/NCBITaxon.owl --create-dirs -o $(TMPDIR)/NCBITaxon-download.owl --retry 4 --max-time 2000 && \
	$(ROBOT) convert -i $(TMPDIR)/NCBITaxon-download.owl -o $(TMPDIR)/$@.owl

exports/NCBITaxon.tsv: mirror/NCBITaxon.owl | exports/
	$(ROBOT) extract \
	--input $< \
	--method MIREOT \
	--branch-from-term NCBITaxon:1 \
	export \
	--header 'ID|Label|SubClassOf [ID]' \
	--entity-select NAMED \
	--sort ID \
	--export $@

exports/TaxonomicSpecies.csv exports/TaxonomicSpecies_parent.csv: exports/NCBITaxon.tsv
	python3 ../scripts/ontology_table_transform.py exports/NCBITaxon.tsv TaxonomicSpecies

exports/ONTIE_organisms.tsv: mirror/ONTIE.owl | exports/
	$(ROBOT) extract \
	--input $< \
	--method MIREOT \
	--branch-from-term http://purl.obolibrary.org/obo/OBI_0100026 \
	export \
	--header 'ID|Label|SubClassOf [ID]' \
	--entity-select NAMED \
	--sort ID \
	--export $@

exports/ONTIE_organisms.csv exports/ONTIE_organisms_parent.csv: exports/ONTIE_organisms.tsv
	python3 ../scripts/ontology_table_transform.py exports/ONTIE_organisms.tsv ONTIE_organisms

# BUG: Handle GAZ manually right now
.PHONY: mirror-GAZ
.PRECIOUS: $(MIRRORDIR)/GAZ.owl
mirror-GAZ: | $(TMPDIR)
	curl -L $(OBOBASE)/GAZ.owl --create-dirs -o $(TMPDIR)/GAZ-download.owl --retry 4 --max-time 2000 && \
	$(ROBOT) convert -i $(TMPDIR)/GAZ-download.owl -o $(TMPDIR)/$@.owl

exports/GAZ.tsv: imports/GAZ_import.owl | exports/
	$(ROBOT) export \
	--input $< \
	--header 'ID|Label|SubClassOf [ID]' \
	--entity-select NAMED \
	--sort ID \
	--export $@

exports/Geolocations.csv exports/Geolocations_parents.csv: exports/GAZ.tsv
	python3 ../scripts/ontology_table_transform.py exports/GAZ.tsv Geolocations
