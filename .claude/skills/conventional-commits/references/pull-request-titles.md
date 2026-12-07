# Pull Request Titles

A squash merge can turn the pull request title into a permanent commit subject. On GitHub the default squash message uses the title for a multi-commit pull request. A repository can also select the pull request title for every squash merge. See [GitHub's squash-merge settings](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/configuring-commit-squashing-for-pull-requests).

**Guidelines:**

- MUST title every pull request with the shared commit header format, regardless of merge strategy. Apply the same type, scope, description and breaking-marker rules.
- SHOULD choose the type of the primary change when the pull request spans several types. For example, use `ci` for a pipeline change with an incidental documentation edit.
- MUST keep the title to the header. Put body text and footers in the pull request description following the project's description practices.
- MUST use plain descriptive prose for issue titles. An issue states the problem or deliverable.

To run the [header checks](./header-checks.md#run-the-validator) on a proposed title, pass the title as a single line.

## Breaking Changes in a Title-Only Squash Merge

Suppose a repository uses only the pull request title for its default squash commit message. For a refactor that drops support for a configuration file, use this title.

```text
refactor(config)!: stop loading config.local.json
```

In the pull request description, tell users to move their settings from `config.local.json` to `config.json`. If the merger accepts the default message, the title becomes the commit subject and the body is empty. The `!` signals the breaking change in the commit. The migration instructions stay in the pull request description.

The [complete commit in Breaking Changes](./body-and-footers.md#breaking-changes) shows the same change with an unmarked subject, `refactor(config): read settings from a single file`. Its `BREAKING CHANGE:` footer signals the incompatibility and records the migration instructions in the commit.
