# Screenshots & recording

The source, tests and documentation are complete. These two submission assets
must be captured on a phone (or a phone-sized emulator) by the submitter.

## Screenshots — one phone, all required states

Save images in this folder using these names:

| File | State |
|---|---|
| `01-default-light-en.png` | Notice list, unread badges, light theme, English |
| `02-expanded-en.png` | A card expanded in place |
| `03-save-failed-snackbar.png` | Rollback + dark navy snackbar with amber RETRY |
| `04-loading-skeleton.png` | Cold start (5 s skeleton) |
| `05-empty-general.png` | "No notices yet" |
| `06-error-retry.png` | Load error with Retry |
| `07-empty-unread.png` | "You're all caught up" |
| `08-dark.png` | Dark theme list |
| `09-bangla.png` | Bangla list |
| `10-mark-all-read.png` | After Mark all read |
| `11-refresh.png` | Pull-to-refresh in progress |
| `12-debug-sheet.png` | Debug failure switches (optional evidence) |

## How to trigger each state

1. **Loading** – launch normally (`MOCK_DELAY_MS` default `5000`); capture
   within the first five seconds.
2. **Expanded** – tap any unread card.
3. **Save failed** – in debug, long-press the "Notices" title → enable
   *Fail next single save* → tap an unread card.
4. **Bulk rollback** – same sheet → *Fail next bulk save* → Mark all read.
5. **Empty** – sheet → *Return empty dataset* → pull to refresh.
6. **Error** – sheet → *Fail next load* → pull to refresh (or restart).
7. **Unread empty** – Mark all read, then select the Unread chip.
8. **Dark / Bangla** – change the device theme / language (system-driven).

## Recording (~30 s)

Suggested flow: cold start → skeleton → list → expand an unread card → Mark all
read → trigger a save failure → RETRY → pull-to-refresh → switch language to
Bangla → toggle dark mode.
