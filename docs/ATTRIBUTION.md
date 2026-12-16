# Attribution

External sources consulted for this repository, with license class. Short paraphrases only; no copyrighted material is reproduced at length.

License classes use a controlled vocabulary: `MIT`, `Apache-2.0`, `GPL-2.0-only`, `CC-BY-3.0`, `CC-BY-4.0`, `CC-BY-SA-4.0`, `Community-Spec-1.0`, `Public domain`, `Public statute`, `EU legal act`, `Own repository (MIT)`, `Referenced only (copyrighted)` and `Referenced only (unverified)`. `Referenced only` means the source is cited by link only and no text is reproduced; `unverified` means the license could not be confirmed.

| Source | URL | License class | Used for |
|---|---|---|---|
| Agent Skills specification | https://agentskills.io/specification | Referenced only (unverified) | skill frontmatter, progressive loading |
| Semantic Versioning 2.0.0 | https://semver.org/ | CC-BY-3.0 | version rules in map-release |
| GitHub Spec Kit repository | https://github.com/github/spec-kit | MIT | phase gates and change-directory idea |
| OpenSpec repository | https://github.com/Fission-AI/OpenSpec | MIT | change folder and validation idea |
| AWS AI-DLC announcement | https://aws.amazon.com/blogs/devops/ai-driven-development-life-cycle/ | Referenced only (copyrighted) | stage and gate structure |
| Google engineering practices | https://google.github.io/eng-practices/review/ | CC-BY-3.0 | review path in map-review |
| DORA metrics report | https://dora.dev/ | CC-BY-4.0 | release and operate measures |
| Atlassian incident handbook | https://www.atlassian.com/incident-management/handbook | Referenced only (copyrighted) | postmortem structure |
| Git documentation | https://git-scm.com/docs | GPL-2.0-only | commit conventions |
| GitHub Actions documentation | https://docs.github.com/actions | CC-BY-4.0 | CI workflow |
| Open Source Initiative MIT License | https://opensource.org/license/mit | Referenced only (unverified) | MIT redistribution notice |
| SPDX License List | https://spdx.org/licenses/ | Referenced only (unverified) | license identifier vocabulary |

If a new external link appears in any Markdown file, register it here first; `gates/check-open-source.sh` enforces this.

| Own repository advisory page | https://github.com/LiuZhiDun/my-ai-pm/security/advisories/new | Own repository (MIT) | security reporting |
| GitHub Actions badge (ci.yml) | https://github.com/LiuZhiDun/my-ai-pm/actions/workflows/ci.yml/badge.svg | Own repository (MIT) | CI status badge |

## GitHub workflow sources (docs/GITHUB.md)

| Source | URL | License class | Used for |
|---|---|---|---|
| GitHub repository visibility documentation | https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/managing-repository-settings/setting-repository-visibility | CC-BY-4.0 | making the repository public |
| GitHub pull requests documentation | https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/proposing-changes-to-your-work-with-pull-requests/about-pull-requests | CC-BY-4.0 | contributor pull-request flow |
| GitHub protected branches documentation | https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches | CC-BY-4.0 | branch protection setup |
| GitHub releases documentation | https://docs.github.com/en/repositories/releasing-projects-on-github/managing-releases-in-a-repository | CC-BY-4.0 | tag-driven release flow |

## Standards baseline sources (docs/STANDARDS.md)

| Source | URL | License class | Used for |
|---|---|---|---|
| Google Style Guides | https://google.github.io/styleguide/ | CC-BY-3.0 | coding style baseline |
| C++ Core Guidelines | https://isocpp.github.io/CppCoreGuidelines/CppCoreGuidelines.html | Referenced only (unverified) | C++ coding guidance |
| PEP 8 | https://peps.python.org/pep-0008/ | Public domain | Python style baseline |
| CERT Secure Coding Standards | https://cmu-sei.github.io/secure-coding-standards/ | Referenced only (unverified) | secure coding rules |
| MISRA | https://misra.org.uk/ | Referenced only (copyrighted) | safety-related C/C++ rules |
| Alibaba p3c | https://github.com/alibaba/p3c | Apache-2.0 | Java coding guidelines |
| Tencent secguide | https://github.com/Tencent/secguide | Referenced only (unverified) | secure coding guidance |
| ISO/IEC 25010 | https://www.iso.org/standard/78176.html | Referenced only (copyrighted) | quality model |
| ISO/IEC 5055 | https://www.iso.org/standard/80623.html | Referenced only (copyrighted) | software quality measurement |
| OWASP Top 10 | https://owasp.org/projects/top-ten/ | CC-BY-SA-4.0 | web application security risks |
| OWASP ASVS | https://asvs.owasp.org/ | CC-BY-SA-4.0 | application security verification |
| CWE Top 25 | https://cwe.mitre.org/top25/archive/2025/2025_cwe_top25 | Referenced only (copyrighted) | weakness prioritization |
| NIST SP 800-218 SSDF | https://csrc.nist.gov/pubs/sp/800/218/final | Public domain | secure software development |
| OWASP SAMM | https://owaspsamm.org/ | CC-BY-SA-4.0 | security program maturity |
| OpenSSF compiler hardening | https://best.openssf.org/Compiler-Hardening-Guides/Compiler-Options-Hardening-Guide-for-C-and-C++.html | Referenced only (unverified) | compiler hardening options |
| OWASP toolchain hardening | https://cheatsheetseries.owasp.org/cheatsheets/C-Based_Toolchain_Hardening_Cheat_Sheet.html | CC-BY-SA-4.0 | toolchain hardening |
| Microsoft SDL practices | https://www.microsoft.com/en-us/securityengineering/sdl/practices | Referenced only (copyrighted) | secure development practices |
| ISTQB | https://istqb.org/ | Referenced only (copyrighted) | testing concepts |
| IEEE 1012 | https://standards.ieee.org/ieee/1012/7324/ | Referenced only (copyrighted) | verification and validation |
| Practical Test Pyramid | https://martinfowler.com/articles/practical-test-pyramid.html | Referenced only (copyrighted) | test levels |
| xUnit Test Patterns | http://xunitpatterns.com/ | Referenced only (copyrighted) | test design patterns |
| Google test sizes | https://testing.googleblog.com/2010/12/test-sizes.html | Referenced only (unverified) | test sizing guidance |
| Google mutation testing | https://testing.googleblog.com/2021/04/mutation-testing.html | Referenced only (unverified) | mutation testing |
| GDPR | https://eur-lex.europa.eu/eli/reg/2016/679/oj/eng | EU legal act | privacy baseline |
| PIPL | http://www.npc.gov.cn/npc/c2/c30834/202108/t20210820_313088.html | Public statute | China personal information protection |
| CCPA | https://oag.ca.gov/privacy/ccpa | Public statute | California privacy rights |
| ISO/IEC 27701 | https://www.iso.org/standard/27701 | Referenced only (copyrighted) | privacy information management |
| NIST Privacy Framework | https://www.nist.gov/privacy-framework | Public domain | privacy risk management |
| Privacy by Design | https://www.ipc.on.ca/sites/default/files/legacy/2018/01/pbd.pdf | Referenced only (unverified) | privacy by design principles |
| OpenChain ISO/IEC 5230 | https://openchainproject.org/license-compliance | Referenced only (unverified) | open-source license compliance |
| SPDX specifications | https://spdx.dev/use/specifications/ | Referenced only (unverified) | license identifiers |
| CycloneDX | https://cyclonedx.org/specification/overview | Apache-2.0 | software bill of materials |
| NTIA SBOM minimum elements | https://www.ntia.gov/report/2021/minimum-elements-software-bill-materials-sbom | Public domain | SBOM baseline |
| SLSA v1.2 | https://slsa.dev/spec/v1.2/ | Community-Spec-1.0 | build integrity |
| OpenSSF Scorecard | https://scorecard.dev/ | Apache-2.0 | supply-chain hygiene |
| EU Cyber Resilience Act | https://digital-strategy.ec.europa.eu/en/policies/cyber-resilience-act | EU legal act | product cybersecurity obligations |
| GB/T 43698 | https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=94FEB278E715BD48566C48804F1A56EC | Referenced only (copyrighted) | software supply-chain security |
| ISO/IEC/IEEE 29148 | https://www.iso.org/standard/72089.html | Referenced only (copyrighted) | requirements engineering |
| ISO/IEC/IEEE 42010 | https://www.iso.org/standard/74393.html | Referenced only (copyrighted) | architecture description |
| UML 2.5.1 | https://www.omg.org/spec/UML/2.5.1/About-UML | Referenced only (copyrighted) | modeling notation |
| C4 model | https://c4model.com/ | CC-BY-4.0 | architecture views |
| OWASP Threat Modeling Cheat Sheet | https://cheatsheetseries.owasp.org/cheatsheets/Threat_Modeling_Cheat_Sheet.html | CC-BY-SA-4.0 | threat modeling |
| Microsoft Threat Modeling Tool | https://learn.microsoft.com/en-us/azure/security/develop/threat-modeling-tool-threats | Referenced only (copyrighted) | threat modeling |
| Refactoring catalog | https://www.refactoring.com/catalog/ | Referenced only (copyrighted) | refactoring techniques |
| SOLID principles | http://butunclebob.com/ArticleS.UncleBob.PrinciplesOfOod | Referenced only (copyrighted) | design principles |
| OWASP Cryptographic Storage | https://cheatsheetseries.owasp.org/cheatsheets/Cryptographic_Storage_Cheat_Sheet.html | CC-BY-SA-4.0 | cryptographic storage |
| FIPS 203 | https://csrc.nist.gov/pubs/fips/203/final | Public domain | post-quantum key encapsulation |
| FIPS 186-5 | https://csrc.nist.gov/pubs/fips/186-5/final | Public domain | digital signatures |
| FIPS 140-3 CMVP | https://csrc.nist.gov/projects/cryptographic-module-validation-program/fips-140-3-standards | Public domain | cryptographic module validation |
| NIST SP 800-57 | https://csrc.nist.gov/pubs/sp/800/57/pt1/r5/final | Public domain | key management |
| NIST SP 800-90A | https://csrc.nist.gov/pubs/sp/800/90/a/r1/final | Public domain | random bit generation |
| PCI DSS | https://www.pcisecuritystandards.org/standards/pci-dss/ | Referenced only (copyrighted) | payment card data security |
| GB/T 39786 | https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=53282C88712CE157043B7A2C590278FC | Referenced only (copyrighted) | information system cryptography |
| GB/T 32907 | https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=7803DE42D3BC5E80B0C3E5D8E873D56A | Referenced only (copyrighted) | SM4 block cipher |
| GB/T 32918.1 | https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=3EE2FD47B962578070541ED468497C5B | Referenced only (copyrighted) | SM2 elliptic curve cryptography |
| GB/T 32905 | https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=45B1A67F20F3BF339211C391E9278F5E | Referenced only (copyrighted) | SM3 hash algorithm |
| GM/Y 5001 guide | http://www.gmbz.org.cn/file/2021-10-27/16ef88be-9607-4d39-af45-d936b9c21244.pdf | Referenced only (copyrighted) | commercial cryptography guidance |
