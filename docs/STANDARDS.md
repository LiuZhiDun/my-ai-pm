# Engineering standards baseline

A curated starting point for choosing engineering standards in this suite. It summarizes
public standards, vendor engineering guides and compliance references gathered during
research; it does not reproduce their text and is not legal or certification advice.

## How to use

1. In `map-design/design.md`, add a `## Standards baseline` section.
2. Write exactly one line per domain, using four `|`-separated fields:
   - `<domain> | <yes|no> | <standard or control> | <reason>`
3. Use `yes` when the change touches that domain. Name a concrete standard, checklist or
   repository gate in the third field; do not write `N/A`.
4. Use `no` when the domain does not apply. Explain why in the fourth field.
5. The `map-design` gate enforces the seven domains, the fields and the `yes`/`no` rules
   (`E_STANDARD`). Selection quality is reviewed in `map-review`; implementation evidence
   stays in the later stage artifacts.

Example:

```text
- coding | yes | Google Style Guides; shellcheck conventions | Shell scripts are the main code surface
- crypto | no | N/A | The change stores no secrets or personal data
```

Standards evolve. Treat the links below as starting points, check the official source for
the current edition, and record deviations in an ADR.

## coding

Baseline to consider: Google Style Guides, C++ Core Guidelines, PEP 8, CERT Secure Coding
Standards, MISRA C/C++, Alibaba Java Coding Guidelines (`p3c`), Tencent `secguide`,
ISO/IEC 25010 (quality model), ISO/IEC 5055 (maintainability, security, reliability,
performance efficiency), plus language- or domain-specific standards such as GB/T 34943,
GB/T 34944, GB/T 38674 and GB/T 39412 where they apply.

Select when code, configuration, infrastructure or SQL changes. Keep functions single-purpose,
make error handling explicit, avoid hidden global state, run the project's linter/formatter,
and treat compiler warnings as defects. For safety-critical C/C++, start from MISRA or CERT
rather than inventing rules.

Links: [Google Style Guides](https://google.github.io/styleguide/),
[C++ Core Guidelines](https://isocpp.github.io/CppCoreGuidelines/CppCoreGuidelines.html),
[PEP 8](https://peps.python.org/pep-0008/),
[CERT Secure Coding](https://cmu-sei.github.io/secure-coding-standards/),
[MISRA](https://misra.org.uk/), [Alibaba p3c](https://github.com/alibaba/p3c),
[Tencent secguide](https://github.com/Tencent/secguide),
[ISO/IEC 25010](https://www.iso.org/standard/78176.html),
[ISO/IEC 5055](https://www.iso.org/standard/80623.html).

## security

Baseline to consider: OWASP Top 10 for web risks, OWASP ASVS for verification levels,
CWE Top 25 for weakness prioritization, NIST SSDF (SP 800-218) for secure development
practices, OWASP SAMM for program maturity, Microsoft SDL practices, OpenSSF and OWASP
compiler/toolchain hardening guides, plus GB/T 22239 (classified protection), GB/T 39204,
ISO/IEC 27001, IEC 62443 and the NIST Cybersecurity Framework where the context requires
them.

Select when the change accepts input, handles authentication/authorization, processes
untrusted files, adds dependencies, builds binaries, exposes a service or touches secrets.
Report findings with a concrete weakness or control reference; prefer safe defaults,
least privilege and fail-closed behavior. This suite's gates are offline and local: they
check structure and hygiene, not runtime exploitation.

Links: [OWASP Top 10](https://owasp.org/projects/top-ten/),
[OWASP ASVS](https://asvs.owasp.org/),
[CWE Top 25](https://cwe.mitre.org/top25/archive/2025/2025_cwe_top25),
[NIST SP 800-218 SSDF](https://csrc.nist.gov/pubs/sp/800/218/final),
[OWASP SAMM](https://owaspsamm.org/),
[OpenSSF compiler hardening](https://best.openssf.org/Compiler-Hardening-Guides/Compiler-Options-Hardening-Guide-for-C-and-C++.html),
[OWASP toolchain hardening](https://cheatsheetseries.owasp.org/cheatsheets/C-Based_Toolchain_Hardening_Cheat_Sheet.html),
[Microsoft SDL practices](https://www.microsoft.com/en-us/securityengineering/sdl/practices).

## quality

Baseline to consider: ISO/IEC/IEEE 29119 for software testing, ISTQB test process concepts,
IEEE 1012 for verification and validation, the test pyramid, xUnit Test Patterns, Google's
test-size guidance and mutation testing, plus DO-178C, ISO 26262 or IEC 62304 for safety
contexts and GB/T 38634, GB/T 30998, GB/T 25000.51 where applicable.

Select when behavior changes or a bug is fixed. Map acceptance criteria to cases at the
cheapest useful level, include boundary and error paths, keep tests isolated and offline,
and record pre-fix failure plus post-fix pass for regressions. Prefer deterministic checks
over manual assertions.

Links: [ISTQB](https://istqb.org/), [IEEE 1012](https://standards.ieee.org/ieee/1012/7324/),
[Practical Test Pyramid](https://martinfowler.com/articles/practical-test-pyramid.html),
[xUnit Test Patterns](http://xunitpatterns.com/),
[Google test sizes](https://testing.googleblog.com/2010/12/test-sizes.html),
[Google mutation testing](https://testing.googleblog.com/2021/04/mutation-testing.html).

## privacy

Baseline to consider: GDPR, China's Personal Information Protection Law (PIPL), CCPA/CPRA,
ISO/IEC 27701, the NIST Privacy Framework, Privacy by Design, plus GB/T 35273, GB/T 42574
and GB/T 43697 where applicable.

Select when the change touches personal data, identifiers, logs, analytics, user profiles,
consent or third-party data sharing. Minimize collection, state purpose and retention,
avoid putting personal data in fixtures or examples, protect data in transit and at rest,
and document deletion/export paths. When unsure whether data is personal, choose `yes`
and describe the assessment.

Links: [GDPR](https://eur-lex.europa.eu/eli/reg/2016/679/oj/eng),
[PIPL](http://www.npc.gov.cn/npc/c2/c30834/202108/t20210820_313088.html),
[CCPA](https://oag.ca.gov/privacy/ccpa),
[ISO/IEC 27701](https://www.iso.org/standard/27701),
[NIST Privacy Framework](https://www.nist.gov/privacy-framework),
[Privacy by Design](https://www.ipc.on.ca/sites/default/files/legacy/2018/01/pbd.pdf).

## opensource

Baseline to consider: OpenChain ISO/IEC 5230 for open-source license compliance, SPDX for
license identifiers, CycloneDX for SBOMs, NTIA minimum SBOM elements, SLSA for build
integrity, OpenSSF Scorecard for supply-chain hygiene, the EU Cyber Resilience Act (CRA)
for products placed on the EU market, and GB/T 43698 where applicable.

Select when adding or updating dependencies, vendoring code, shipping binaries or
containers, changing build/release pipelines or distributing the project. Record license
obligations, keep lockfiles/build steps reproducible, generate an SBOM where the release
path needs one, and register external sources in `docs/ATTRIBUTION.md`.

Links: [OpenChain ISO/IEC 5230](https://openchainproject.org/license-compliance),
[SPDX specifications](https://spdx.dev/use/specifications/),
[CycloneDX](https://cyclonedx.org/specification/overview),
[NTIA SBOM minimum elements](https://www.ntia.gov/report/2021/minimum-elements-software-bill-materials-sbom),
[SLSA v1.2](https://slsa.dev/spec/v1.2/),
[OpenSSF Scorecard](https://scorecard.dev/),
[EU Cyber Resilience Act](https://digital-strategy.ec.europa.eu/en/policies/cyber-resilience-act),
[GB/T 43698](https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=94FEB278E715BD48566C48804F1A56EC).

## design

Baseline to consider: ISO/IEC/IEEE 29148 for requirements engineering, ISO/IEC 15408-1
for security evaluation concepts, ISO/IEC/IEEE 42010 for architecture description, UML,
SysML, C4 for architecture views, ArchiMate, BABOK, OWASP and Microsoft threat-modeling
guidance, GoF design patterns, SOLID, Martin Fowler's refactoring catalog and SEI
technical-debt guidance.

Select when the change alters architecture, data flow, interfaces or a long-lived decision.
State boundaries and non-goals, compare at least two alternatives with costs, record
irreversible choices as ADRs, and threat-model trust boundaries when input crosses them.
Keep abstraction proportional to the problem; patterns are tools, not goals.

Links: [ISO/IEC/IEEE 29148](https://www.iso.org/standard/72089.html),
[ISO/IEC/IEEE 42010](https://www.iso.org/standard/74393.html),
[UML 2.5.1](https://www.omg.org/spec/UML/2.5.1/About-UML),
[C4 model](https://c4model.com/),
[OWASP Threat Modeling Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Threat_Modeling_Cheat_Sheet.html),
[Microsoft Threat Modeling Tool](https://learn.microsoft.com/en-us/azure/security/develop/threat-modeling-tool-threats),
[Refactoring catalog](https://www.refactoring.com/catalog/),
[SOLID principles](http://butunclebob.com/ArticleS.UncleBob.PrinciplesOfOod).

## crypto

Baseline to consider: OWASP Cryptographic Storage Cheat Sheet, FIPS 203/204/205 for
post-quantum algorithms, FIPS 186-5 for digital signatures, FIPS 140-3 validated modules,
NIST SP 800-57 for key management, NIST SP 800-90A for random number generation, PCI DSS
when handling cardholder data, and Chinese commercial cryptography standards such as
GB/T 32907 (SM4), GB/T 32918.1 (SM2), GB/T 32905 (SM3), GB/T 39786, GB/T 37092 and the
GM/Y 5001 guide.

Select when the change introduces encryption, signatures, hashing, randomness, key
storage/rotation, password storage or protocol design. Use vetted libraries and standard
primitives, never invent cryptography, use cryptographically secure randomness, prefer
authenticated encryption, define key lifetime and rotation, and avoid deprecated algorithms
such as MD5, SHA-1, DES/3DES, RC4 and ECB mode. This document gives engineering guidance,
not a cryptographic design review.

Links: [OWASP Cryptographic Storage](https://cheatsheetseries.owasp.org/cheatsheets/Cryptographic_Storage_Cheat_Sheet.html),
[FIPS 203](https://csrc.nist.gov/pubs/fips/203/final),
[FIPS 186-5](https://csrc.nist.gov/pubs/fips/186-5/final),
[FIPS 140-3 CMVP](https://csrc.nist.gov/projects/cryptographic-module-validation-program/fips-140-3-standards),
[NIST SP 800-57](https://csrc.nist.gov/pubs/sp/800/57/pt1/r5/final),
[NIST SP 800-90A](https://csrc.nist.gov/pubs/sp/800/90/a/r1/final),
[PCI DSS](https://www.pcisecuritystandards.org/standards/pci-dss/),
[GB/T 39786](https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=53282C88712CE157043B7A2C590278FC),
[GB/T 32907](https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=7803DE42D3BC5E80B0C3E5D8E873D56A),
[GB/T 32918.1](https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=3EE2FD47B962578070541ED468497C5B),
[GB/T 32905](https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=45B1A67F20F3BF339211C391E9278F5E),
[GM/Y 5001 guide](http://www.gmbz.org.cn/file/2021-10-27/16ef88be-9607-4d39-af45-d936b9c21244.pdf).
