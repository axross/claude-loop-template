# Cross-References

## Preserve the reading route

A link to a formula can settle an eligibility question; the same link cannot
tell a caller which result a mode returns. A link can resolve and still lead
to the wrong authority. A relocated section may also have readers arriving via
a published bookmark outside the checkout.

**Guidelines:**

- SHOULD link a precondition to its Specification, a release procedure to the Policy that grants permission, and a summary term to its full Definition when the calculation matters.
- MUST inventory controlled callers, published bookmarks and shipped export entries separately. Search docs, agent instructions, templates, code comments, test messages and scripts. Redirect editable callers to the live owner.
- MUST check whether a fragment also selects a record or table row. Preserve that identifier or update and exercise the selector.
- MUST keep a supported path or fragment usable. If it already serves the reader’s decision, keep the owning passage there and link to it from the subject index. If the owner moves, retain an entry that reaches the new passage. In an OKF bundle, an editable Markdown page kept for a bookmark still has to pass the [whole-root check](./validators.md#check-the-whole-documentation-root). For uncertain external use, consult the published contract or maintainer and preserve the route pending a decision.
- MAY remove obsolete pages, headings and previous-path lists within an explicitly authorized retirement. Record its scope and authority in the change review, update inbound links and verify the affected distributions. A repository search alone cannot establish that an external bookmark is unused.
- MUST repair prose whose meaning depended on its former position, including “the table above”, “see below” and “this guide owns”.

## Portable targets

In OKF a leading slash resolves from the bundle root. A relative path resolves
from the directory of the file containing it, including in source metadata.
Choose the citation while the source is open. Check how the project delivers
the manual.

- **Checkout only.** A runbook at `docs/release.md` can cite
  `../README.md#release-approval`. Open that file and heading in the
  checkout at the runbook's revision.
- **Published by copying the docs directory.** A link to a sibling source
  tree will leave that copy. Link to an accessible file at the verified
  revision or ship a permitted excerpt in the bundle. Give the excerpt's
  source path and revision where available, and link it from the exact claim
  it supports. Where no published source URL is available, a local checkout
  path alone gives the recipient nothing to inspect.
- **Published by an exporter.** A branch-relative link can follow a workflow
  alongside its runbook if the exporter rewrites it to the verified source
  revision. Open the link in the actual export and check the file and section.

**Guidelines:**

- SHOULD use file-relative links for readers browsing local Markdown. Use the exact filename, percent-encode spaces and retain the fragment when the destination is a section.
- MUST keep navigation between indexes, concepts and bundled assets usable offline. Embedded images and local OKF path fields resolve inside the bundle in both distributions.
- SHOULD use branch-relative source links when the intended readers have the checkout or the exporter resolves those links. Keep a historical citation pinned to the revision it describes.
- MUST give an exported source outside the bundle a URL pinned to the source revision the manual cites, or include a permitted copy or attributed excerpt inside the bundle. Verify the cited passage from the delivered manual. Preserve immutable evidence and its approved assets byte-for-byte.
