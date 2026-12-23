## Customize Makefile settings for fovt
## 
## If you need to customize your Makefile, make
## changes here rather than in the main Makefile

# Definition
#redefinition of ANNOTATE_CONVERT_FILE from the Makefile
ANNOTATE_CONVERT_FILE = annotate --ontology-iri $(ONTBASE)/$@ --annotation owl:versionInfo $(VERSION) convert -f ofn --output $@.tmp.owl && mv $@.tmp.owl $@

# Special cases
# Since ODK 1.7 the mirror rules only exist with MIR=true, so these
# rules must not be defined when imports are not being refreshed.
ifeq ($(IMP),true)
# ODK 1.7 no longer provides this rule; the oba rule below uses it.
$(IMPORTDIR)/%_terms_combined.txt: $(IMPORTSEED) $(IMPORTDIR)/%_terms.txt
	cat $^ | grep -v ^# | sort | uniq > $@

imports/oba_import.owl: mirror/oba.owl imports/oba_terms_combined.txt
	@if [ $(IMP) = true ]; then $(ROBOT) extract -i $< -T imports/oba_terms_combined.txt --force true --method BOT \
		remove --term UBERON:0005156 --axioms EquivalentClasses \
		query --update ../sparql/inject-subset-declaration.ru \
		$(ANNOTATE_CONVERT_FILE); fi

.PRECIOUS: imports/oba_import.owl

imports/pato_import.owl: mirror/pato.owl imports/pato_terms.txt
	@if [ $(IMP) = true ]; then \
		$(ROBOT) extract --method BOT \
		    	-i $< \
				-T imports/pato_terms.txt \
			remove \
				--term UBERON:0000379 \
			$(ANNOTATE_CONVERT_FILE); fi
.PRECIOUS: imports/pato_import.owl
endif # IMP=true