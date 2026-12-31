# Dastyarsaz workflow action buttons

This customization is based on upstream Sveltia CMS `v5.26.1` and is deliberately opt-in per
collection. Dastyarsaz enables it only for `community-projects`; collections that omit the option
keep the upstream status menu and save behavior.

## Source changes

- `src/lib/types/public.js`: documents `workflow_action_buttons` on collection configuration.
- `src/lib/components/contents/details/toolbar.svelte`: gates the button layout and explicit draft
  and review save intents behind that option.
- `src/lib/components/workflow/entry-status-menu.svelte`: renders the current status as a badge and
  available stages as separate buttons, while retaining the existing native transition handler.
- `src/lib/services/contents/editor/save-control.svelte.js`: lets the toolbar choose the existing
  save flow's review prompt answer. It does not create another save or workflow implementation.
- Related component and service tests cover the opt-in behavior and action paths.

`Save Draft` calls `save()` and the existing `saveEntryDraftFlow` with the native review prompt
answered “later”. `Send for Review` calls the same save flow with that prompt answered “send”; the
flow persists the entry first, then calls the native `updateWorkflowStatus`. For an already saved,
unchanged draft, the workflow component calls `updateWorkflowStatus` itself. Reviewer stage actions
also use the existing handler. Existing validation, backend permissions, pull request updates,
optimistic status changes, dialogs, and error reporting remain in their original services.

## Dastyarsaz integration

The Astro site pins the customized package to an immutable GitHub Release tarball and keeps the
official `@sveltia/cms@5.26.1` installed under the `@sveltia/cms-upstream` npm alias as a rollback
option. `astro-loader-sveltia-cms` resolves the direct customized package because its version
satisfies the loader's peer/dependency range. Only the `community-projects` collection receives
`workflow_action_buttons: true`.

To roll back, change the direct `@sveltia/cms` dependency to `npm:@sveltia/cms-upstream@5.26.1`,
remove the customization flag from the collection, update the lockfile, and rebuild. Keep the
alias until the customized package has been exercised in the preview environment.

## Updating upstream

For a future upstream update, fetch the new official tag into the fork, reapply the small source
changes listed above, regenerate generated public types/schema with the upstream build scripts, and
run the focused browser tests plus the full Sveltia build. Resolve conflicts in the toolbar,
workflow status component, and save control against the new native action paths; do not carry the
old code blindly. Publish a new immutable release tarball, update the Dastyarsaz dependency and
lockfile, and retain the prior release as a rollback target. The patch is localized to three runtime
files plus the public config type and tests, so rebase cost should stay bounded, but workflow code
changes still require manual review on every upstream version.

## Build and package

From the Sveltia checkout, build with `pnpm build`, then run
`scripts/package-dastyarsaz-release.sh [output.tgz]`. The package script copies the built npm package
and removes source maps that are not needed by the Astro consumer. Do not replace the original
upstream distribution or publish this artifact to the production CMS without preview verification.
