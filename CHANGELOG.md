# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Security

- Bump vite to 7.3.8 (via vitest ^3.2.4) to fix CVE-2026-140097 / GHSA-p4f5-76q4-ffq7 in the dev server (WYREAI-2194).
- Bump fast-xml-parser to ^5.12.1 to fix GHSA-7cfw-w2rf-f3jc (quadratic-time validator scan) and GHSA-474x-hrwr-fgx4 (stop-node rescans). The parser now sets `htmlEntities: true` so numeric character references such as `&#39;` keep decoding as they did in v4.

### Changed

- **Docker image now runs on Node.js 26 (`node:26-alpine`); Node.js 22 is the minimum.** Node.js 20 reached end of life on 2026-04-30. This releases the Node 26 base image bump merged in #5.
- Release images are now signed with cosign keyless signing (Sigstore, GitHub OIDC), by digest. The release workflow pin moves to `WYRE-AI/reusable-workflows@4c8ca03`, and the caller grants `actions: read` where it was missing. See "Verifying the image" in the README.

### Fixed

- **The HTTP transport no longer exits on a malformed request (WYREAI-741).** The request
  target was parsed against the client-supplied `Host` header, and a value that does not parse
  (or a target such as `//`) threw inside the request listener before authentication. The
  target is now parsed against a fixed base, so `Host` is no longer consulted, and a target
  that still cannot be parsed gets a `400` JSON response while the server keeps running.

### Added
- Initial release: MCP server for Customer Thermometer's customer feedback / NPS survey API.
- List tools: `customerthermometer_get_thermometers`, `customerthermometer_get_recipient_lists`.
- Recipient tools: `customerthermometer_add_recipient_to_list`, `customerthermometer_unsubscribe_recipient`.
- Sending tools: `customerthermometer_send_email`, `customerthermometer_get_credits`.
- Reporting tools: `customerthermometer_get_nps_value`, `customerthermometer_get_happiness_value`, `customerthermometer_get_blast_results`, `customerthermometer_get_comments`.
