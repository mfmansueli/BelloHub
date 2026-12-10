// The pages a personal link opens (/m/{token}, /p/{token}): one lazy chunk, so the first screen of a booking page does
// not carry them (docs/10 section 1, the JavaScript budget). One module rather than one import per page, so a link
// fetches one chunk and the pages share their helpers without small shared chunks. TokenLayout loads it beside the
// link's data, behind the same skeleton, so it adds no step of its own.

export { CancelPage } from '../routes/manage/CancelPage';
export { ManagePage } from '../routes/manage/ManagePage';
export { ReschedulePage } from '../routes/manage/ReschedulePage';
export { PortalPage } from '../routes/portal/PortalPage';
export { RebookPage } from '../routes/portal/RebookPage';
