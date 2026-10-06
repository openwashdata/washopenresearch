# Brief for the JeSLIB Data in Action paper

Lars Schöbitz's written answers, one per section of the JeSLIB Data in Action template, collected on 2026-10-05. Every version of the paper (the two agent drafts v1 and v2, and v3) uses this brief. The answers under "Answer" are verbatim. Anything added by the agent is under "Facts added" and marked as such.

## 1. Title

Template: "The title should be a clear but concise description of the data the manuscript reports. It must include the word 'data' or 'dataset'."

### Answer

washopenresearch: how FAIR is WASH? Dataset on data sharing practices in the water sanitation and hygiene sector

## 2. Authors

Template: "List the full name, institutional affiliation, institutional postal address, and email address for each author. Include ORCIDs for authors who have one. Indicate which author is the Corresponding Author."

Order: Lars Schöbitz (corresponding author), Mian Zhong, Ludwig Luz, Yash Dubey, Elizabeth Tilley.

### Answer

Schöbitz affiliation is ETH Zürich, address from ghe.ethz.ch, tilley the same. tilley orcid. Dubey is with

yash.dubey@gess.ethz.ch
Address

ETH Zürich
Yash Dubey
Energie- und Technologiepolitik
CLD  C 11
Clausiusstrasse 37
8092 Zürich
Switzerland

Mian needs new affiliation that I need to ask her for.

### Facts added (agent)

| Author | Affiliation and postal address | Email | ORCID |
|---|---|---|---|
| Lars Schöbitz (corresponding) | Global Health Engineering, ETH Zürich, Clausiusstrasse 37, CLD D 10.1, 8092 Zürich, Switzerland | lschoebitz@ethz.ch | 0000-0003-2196-5015 |
| Mian Zhong | open: new affiliation to be asked | open | 0009-0009-4546-7214 |
| Ludwig Luz | open: not given yet | lluz@ethz.ch (DESCRIPTION) | 0009-0007-9248-3204 |
| Yash Dubey | Energy and Technology Policy (Energie- und Technologiepolitik), ETH Zürich, Clausiusstrasse 37, CLD C 11, 8092 Zürich, Switzerland | yash.dubey@gess.ethz.ch | 0009-0001-2849-970X |
| Elizabeth Tilley | Global Health Engineering, ETH Zürich, Clausiusstrasse 37, CLD D 10.1, 8092 Zürich, Switzerland | open | 0000-0002-2095-9724 (ORCID public search, record lists ETH Zurich; to confirm) |

The GHE address is from the contact block on https://ghe.ethz.ch/ (checked 2026-10-05). The emails and the first four ORCIDs are from DESCRIPTION.

## 3. Background

Template: "The purpose and objective of the data presented, to provide background and put the data in context. Why were the data collected? Are the data a side-product of another study?"

### Answer

We started collecting this data because we wanted to generate a baseline for current data sharing practices in the WASH sector. The baseline supports us to build arguments that current data management practices are poor and do not follow best practices. It helps us answer questions on the types of files that are attached to papers or deposited in repositories and identify data which could be valuable to republish following our data sharing workflows established through openwashdata. As we also provide online course on data science with R, Git & GitHub, Quarto, and integrate fair data sharing practices as an activity part of a capstone project, we intend to track participants in the future to identify if our courses have left a lasting impact on research practices.

### Facts added (agent)

- The project is funded by the Open Research Data Program of the ETH Board (package website sidebar) and is part of openwashdata.
- v0.0.1 was released on 2024-05-13 (Zenodo concept DOI 10.5281/zenodo.11185699).
- The PLOS Water research article will analyse the data (#54).
- Note for the drafts: a Data in Action article must not contain conclusions. The judgement that current practices are poor belongs to the PLOS Water article. Here it can only appear as the purpose ("to establish a baseline of data sharing practices").

## 4. Value of the Data

Template: "Why might your data be of value to other researchers for reuse? Do not include conclusions or inferences. This section may be presented as a bulleted list."

### Answer

- metascience researchers with an interest in fair data sharing practices, possibly applying the same data generation for other fields of research
- journal editors interested in changing data sharing practices and increasing capacity for journal reviewers to respond to data availability statements, requesting data to be deposited if deemed appropriate
- funders interested in funding rigorous research, as the dataset supports identifying where such practices are already in place
- WASH researchers looking at discovering data sources for reuse
- our own course evaluation and impact measurement at openwashdata

## 5. Related Research Article(s)

Template: "Include a citation for any related publications or outputs, for example, research papers you have published that are based on the same data. If there are multiple outputs, present them as a bulleted list. If there are none, enter 'None' or 'Not applicable'."

### Answer

Plos water article is in draft

### Facts added (agent)

- An article in draft has no citation yet. Options for the drafts: "Not applicable", or a line naming the article as in preparation. Chicago author-date allows an unpublished manuscript entry. Update at submission if the PLOS Water article is a preprint or submitted by then.

## 6. Data description and Methods

Template: "This section describes the dataset and how you acquired the data. Provide a complete description of the experimental design and methods used to acquire these data. If the data were processed in any way, include how and why. You must provide sufficient detail for other researchers to reproduce the data. This section should be purely descriptive and not offer any interpretation of the data."

Sources for the drafts: README.Rmd, NEWS.md, data-raw/README.md, data-raw/dictionary.csv, issues #54, #59, #76.

### Answer

yes, I would like to add the evolution of this dataset and the impact AI had on actually reworking it into it's current state. The paper will also receive a declaration of AI statement that links to a declaration build from the git history of this repo. I am yet to decide how this declaration should be structured exactly and whether it's a seperate DOI or stays within the same repository.

### Facts added (agent)

Counts from the git history of the branch point (origin/dev 72b12bc), 2026-10-05:

- 133 commits, the first on 2023-12-21.
- 49 commits carry an `Assisted-by: Claude` trailer, the first on 2026-07-07. 22 commits carry the older `Co-Authored-By: Claude` trailer. 1 commit carries `Human-authored: true`.
- 10 prompts are archived in `prompts/`.
- The release history for the evolution: v0.0.1 (2024-05-13), 0.1.0 (2026-07-07), 0.3.0 (2026-08-20), 0.4.0 (2026-09-09), 0.5.0 (2026-10-02). NEWS.md has an entry for each.
- The AI declaration is undecided (structure, and whether it gets its own DOI or stays in this repository). The drafts leave a placeholder citation for it.

## 7. Update and versioning policy (end of Data description and Methods)

Proposed points: (1) monthly releases as minor versions; (2) what a release may change: new journal issues appended, corrections through decision sheets with a changelog line, no article lost without a listed reason; (3) uncnewsletter and datapapers frozen, still built but not updated; (4) new sources added as new datasets, never changing existing ones; (5) a major version signals a schema change; (6) citation: the version DOI of the described release as version of record, the concept DOI for the dataset that keeps changing; (7) NEWS.md as the update log with a coverage table in every release.

### Answer

7. 1 to 4 confirmed. 5. I don't think there would every be a schema change, what could that be? And if not, does that mean this submission should be 1.0.0 rather than the planned 0.6.0? 6. yes, but maybe 1.0.0. 7. yes.

tell me again what is planned for washarticles?

## 8. Limitations

Template: "Describe any limitations of the data. These could be any problems with data collection or curation, small sample sizes, quality of dataset, data biases, etc. Limitations may be presented as a bulleted list."

### Answer

- papers that are not actually WASH papers seen strictly by wash researchers
- deposited in repository, but not actually following any fair principles or the repository being fair. could form an analysis, though
- uncnewsletter and datapaers might just need to be removed or at least not shipped as individual data resources. I need to look at the 8 data papers also in more detail.

## 9. Acknowledgements

Template: ethics approval and consent to participate; funding (funder, grant numbers, initials of the authors who received each award); other acknowledgements.

### Answer

yes, removed email addresses. funding doesn't have a grant number, tilley and schöbitz received it. no additional authors.

### Facts added (agent)

- Ethics: no human participants. The statement points to the README section "Data acquisition, legal basis and ethics" (#91) and says that author email addresses were removed from the data and from the git history (#94).
- Funding: Open Research Data Program of the ETH Board, no grant number, received by E.T. and L.S.
- Other acknowledgements: none (read from "no additional authors"; to confirm).

## 7a. washarticles (follow-up to stop 7)

### Answer

yes, mention it as one extension.

## 10. Conflict of interest

Template: "Please note any potential conflict of interest or competing interest, including but not limited to direct or indirect financial gains or non-financial implications."

### Answer

Yes, authors have roles as editor (tilley) and newly also reviewer for washdev (Lars).

### Facts added (agent)

- Four datasets come from IWA journals, and `washdev` is the Journal of Water, Sanitation and Hygiene for Development. The statement names Elizabeth Tilley's editor role and Lars Schöbitz's reviewer role at washdev. Tilley's exact title (editor, associate editor, editor-in-chief) is to confirm.

## 11. Word count scope

### Answer

keep that.

(The count covers Background to Limitations, without the abstract, Table 1, Additional Information and the references.)

## 12. Cover letter: purpose and expected contribution

### Answer

i am happy with the summary provided for the cover letter

### The summary Lars accepted (agent text, 2026-10-05)

Diamond open access, a genuine data paper track, editors who specialise in research data management, and a readership of data librarians who support researchers. JeSLIB has no fees, publishes under CC BY with author-retained copyright, and its Data Editor checks data deposits. The other venues considered fell out: Data Science Journal has no data paper track, JDIS introduced APCs in 2026, JOSS publishes software rather than data, and washdev was excluded because the data measure washdev and the authors hold editor and reviewer roles there. Scientific Data was not part of the original comparison; its APC (£2,150, $2,690 or €2,390, checked 2026-10-05) fails the cost criterion.

## Open items

- Mian Zhong's new affiliation (Lars asks her); Ludwig Luz's affiliation; Elizabeth Tilley's email and the confirmation of her ORCID and of her exact editor title at washdev.
- Other acknowledgements: confirm "none".
- Decided 2026-10-05: the paper describes 1.0.0, the release from which the schema stays stable. The das_type unification, the decision on uncnewsletter and datapapers, and the schema items of #75 land before it; monthly releases continue as 0.6.0 and later meanwhile.
- Whether uncnewsletter and datapapers stay as datasets (stop 8).
- The structure and home of the AI declaration (stop 6).
