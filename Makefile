.PHONY: clean all docs sitemap
.PRECIOUS: data/topictree.%.json docs/%.md

BASE_URL := https://bramp.net/khan-index
DOC_HTMLS := docs/bg.html docs/bn.html docs/ca.html docs/cs.html docs/da.html \
	docs/de.html docs/en.html docs/es.html docs/fr.html docs/gu.html \
	docs/hi.html docs/hy.html docs/id.html docs/in.html docs/it.html \
	docs/ja.html docs/ka.html docs/ko.html docs/mn.html docs/nb.html \
	docs/nl.html docs/pl.html docs/pt-pt.html docs/pt.html docs/sr.html \
	docs/sv.html docs/ta.html docs/tr.html docs/zh-hans.html

all: docs/index.html docs docs/sitemap.xml

docs: $(DOC_HTMLS)

sitemap:
	python3 generate-sitemap.py

docs/sitemap.xml: generate-sitemap.py docs/index.html $(DOC_HTMLS)
	python3 generate-sitemap.py

clean:
	rm docs/*

docs/index.md: docs
	go run index.go > $@

docs/index.html: docs/index.md header.md footer.md
	pandoc \
		-f gfm -t html -s                          \
		-M lang="en"                               \
		-M title="(Unofficial) Khan Academy Index" \
		-M description="Unofficial index of Khan Academy articles and video playlists across 29 languages and curricula." \
		-M canonical="$(BASE_URL)/"                \
		-V url="https://khanacademy.org/" \
		--lua-filter meta-vars.lua    \
		--lua-filter=change-links.lua \
		header.md $< footer.md -o $@

docs/%.html: docs/%.md header.md footer.md
	pandoc \
		-f gfm -t html -s --toc       \
		--metadata-file=docs/$*.yaml  \
		-M canonical="$(BASE_URL)/$*.html" \
		--lua-filter meta-vars.lua    \
		header.md $< footer.md -o $@

docs/%.md: data/topictree.%.json tree.go 
	go run tree.go $< docs/$*.md docs/$*.yaml

# The topictree.en.json has a few different languages, lets manually break them out.
docs/ca.md: data/topictree.en.json tree.go
	go run tree.go --curriculum_key='ca-.*' $< docs/ca.md docs/ca.yaml

docs/en.md: data/topictree.en.json tree.go
	go run tree.go --curriculum_key='^(us-cc|)$$' $< docs/en.md docs/en.yaml

docs/in.md: data/topictree.en.json tree.go
	go run tree.go --curriculum_key='in-in' $< docs/in.md docs/in.yaml

data/topictree.%.json:
	mkdir -p data
	curl https://$*.khanacademy.org/api/v1/topictree | python -m json.tool > $@
