# Security and authorization policy

CyberX Pro is intended for defensive work on assets owned by the operator or explicitly authorized in writing.

Before any assessment is run, the operator must record:
- the exact domain or asset in scope;
- the owner or authorizing organization;
- the permitted assessment scope;
- the authorization expiry date; and
- an explicit confirmation that permission exists.

Out-of-scope assets must not be tested. Do not use this application for exploitation, password guessing, phishing, malware, denial of service, evasion, persistence, or unauthorized access.

The initial release only records authorization and exposes a safe module catalogue. It does not execute network scans. Authorization records in this foundation API are in-memory and are lost when the server restarts; production persistence and identity verification are required before deployment for real assessments.
