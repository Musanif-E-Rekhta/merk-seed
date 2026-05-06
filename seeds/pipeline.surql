-- Sarab ingestion-pipeline fixture.
--
-- One uploaded asset (the actual Sarab.pdf in `novels/`) is shared by
-- five concurrent jobs at different stages so the admin UI shows a
-- realistic queue without us running real OCR/LLM steps.
--
-- Stage ladder:
--   sarab_upload    — stage 1, just uploaded, no steps yet
--   sarab_processing — stage 2, mid-OCR with live logs
--   sarab_review    — stage 3, drafts + one flagged
--   sarab_edit      — stage 4, drafts approved
--   sarab_published — stage 5, linked to book:sarab
--
-- Plus a couple of placeholder jobs for other novels so the queue
-- isn't all Sarab.

CREATE uploaded_asset:sarab_pdf SET
    user = user:bilal_editor,
    filename = 'Sarab+by+M.A.Rahat.pdf',
    mime = 'application/pdf',
    size_bytes = 4523000,
    bucket = 'local',
    object = 'uploads/bilal_editor/Sarab.pdf',
    status = 'ready',
    pages = 320,
    created_at = time::now() - 7d;

CREATE ai_model:claude_opus_4_7 SET provider = 'anthropic', name = 'claude-opus-4-7',
    label = 'Claude Opus 4.7 (1M)', input_cost_per_million = 15.0,
    output_cost_per_million = 75.0, is_active = true;
CREATE ai_model:gpt_5 SET provider = 'openai', name = 'gpt-5', label = 'GPT-5',
    input_cost_per_million = 12.5, output_cost_per_million = 50.0, is_active = true;
CREATE ai_model:gemini_2_5_pro SET provider = 'google', name = 'gemini-2.5-pro',
    label = 'Gemini 2.5 Pro', input_cost_per_million = 3.5,
    output_cost_per_million = 14.0, is_active = true;

-- Job A: just uploaded
CREATE ingestion_job:sarab_upload SET asset = uploaded_asset:sarab_pdf,
    hint_title = 'Sarab', hint_title_ur = 'سراب', hint_author = 'M. A. Rahat',
    pages = 320, size_bytes = 4523000, stage = 1, status = 'queued',
    ai_provider = 'anthropic', ai_model = 'claude-opus-4-7',
    overall_confidence = NONE, chapters_total = NONE, chapters_flagged = NONE,
    tokens_used = 0, est_cost_usd = 0.0,
    created_by = user:bilal_editor, created_at = time::now() - 1h;

-- Job B: mid-process with live logs
CREATE ingestion_job:sarab_processing SET asset = uploaded_asset:sarab_pdf,
    hint_title = 'Sarab', hint_title_ur = 'سراب', hint_author = 'M. A. Rahat',
    pages = 320, size_bytes = 4523000, stage = 2, status = 'running',
    ai_provider = 'anthropic', ai_model = 'claude-opus-4-7',
    overall_confidence = 0.91, chapters_total = NONE, chapters_flagged = NONE,
    tokens_used = 124000, est_cost_usd = 1.86,
    created_by = user:bilal_editor, created_at = time::now() - 30m;
CREATE pipeline_step:sproc_1 SET job = ingestion_job:sarab_processing, n = 1, label = 'Parsing PDF',
    status = 'done', detail = '320 pages parsed', started_at = time::now() - 28m,
    finished_at = time::now() - 27m;
CREATE pipeline_step:sproc_2 SET job = ingestion_job:sarab_processing, n = 2, label = 'Running OCR (Urdu)',
    status = 'running', detail = NONE, started_at = time::now() - 26m, finished_at = NONE;
CREATE job_log_entry:sproc_l1 SET job = ingestion_job:sarab_processing, t = time::now() - 28m,
    kind = 'info', message = 'Pipeline started';
CREATE job_log_entry:sproc_l2 SET job = ingestion_job:sarab_processing, t = time::now() - 27m,
    kind = 'ok', message = 'Parsing PDF — done: 320 pages parsed';
CREATE job_log_entry:sproc_l3 SET job = ingestion_job:sarab_processing, t = time::now() - 26m,
    kind = 'info', message = 'Running OCR (Urdu) — running';
CREATE job_log_entry:sproc_l4 SET job = ingestion_job:sarab_processing, t = time::now() - 10m,
    kind = 'info', message = 'OCR confidence on page 38: 0.71 (will retry low-confidence pages)';

-- Job C: ready for review (drafts present, one flagged)
CREATE ingestion_job:sarab_review SET asset = uploaded_asset:sarab_pdf,
    hint_title = 'Sarab', hint_author = 'M. A. Rahat',
    pages = 320, size_bytes = 4523000, stage = 3, status = 'paused',
    ai_provider = 'anthropic', ai_model = 'claude-opus-4-7',
    overall_confidence = 0.89, chapters_total = 5, chapters_flagged = 1,
    tokens_used = 380000, est_cost_usd = 5.70,
    created_by = user:bilal_editor, created_at = time::now() - 3d;
FOR $n IN [1,2,3,4,5] {
    CREATE type::thing('chapter_draft', 'srev_d' + <string>$n)
        SET job = ingestion_job:sarab_review, n = $n,
            title_ur = 'باب ' + <string>$n,
            title_en = 'Chapter ' + <string>$n,
            page_range = <string>(($n - 1) * 64 + 1) + '-' + <string>($n * 64),
            ai_content = '## Chapter ' + <string>$n + '\n\nDraft body extracted from OCR + LLM clean-up.',
            ai_content_format = 'markdown',
            ai_summary = 'Summary for chapter ' + <string>$n,
            themes = ['memory', 'identity', 'time'],
            entities = ['Karachi', 'Lahore'],
            confidence = IF $n = 3 THEN 0.62 ELSE 0.91 END,
            status = IF $n = 3 THEN 'flagged' ELSE 'pending' END,
            flag_reason = IF $n = 3 THEN 'low OCR confidence' ELSE NONE END,
            pages_re_ocr_count = 0,
            created_at = time::now() - 2d;
};

-- Job D: in edit (drafts approved, metadata being polished)
CREATE ingestion_job:sarab_edit SET asset = uploaded_asset:sarab_pdf,
    hint_title = 'Sarab', hint_author = 'M. A. Rahat',
    pages = 320, size_bytes = 4523000, stage = 4, status = 'paused',
    ai_provider = 'anthropic', ai_model = 'claude-opus-4-7',
    overall_confidence = 0.93, chapters_total = 5, chapters_flagged = 0,
    tokens_used = 410000, est_cost_usd = 6.15,
    cover_color = 'parchment', cover_glyph = 'crescent',
    created_by = user:bilal_editor, created_at = time::now() - 7d;
CREATE cover_variant:sedit_v1 SET job = ingestion_job:sarab_edit, bucket = 'local',
    object = 'covers/sarab_edit/parchment.png', is_selected = true,
    prompt = 'Parchment palette with crescent glyph';
CREATE cover_variant:sedit_v2 SET job = ingestion_job:sarab_edit, bucket = 'local',
    object = 'covers/sarab_edit/midnight.png', is_selected = false,
    prompt = 'Midnight palette with star glyph';

-- Job E: published (linked to book:sarab)
CREATE ingestion_job:sarab_published SET asset = uploaded_asset:sarab_pdf,
    book = book:sarab, hint_title = 'Sarab', hint_author = 'M. A. Rahat',
    pages = 320, size_bytes = 4523000, stage = 5, status = 'completed',
    ai_provider = 'anthropic', ai_model = 'claude-opus-4-7',
    overall_confidence = 0.94, chapters_total = 5, chapters_flagged = 0,
    tokens_used = 425000, est_cost_usd = 6.38,
    cover_color = 'parchment', cover_glyph = 'crescent',
    created_by = user:bilal_editor, created_at = time::now() - 30d;

-- Other novels in the queue at stage 1
CREATE uploaded_asset:devta_pdf SET user = user:bilal_editor, filename = 'Devta-vol-1.pdf',
    mime = 'application/pdf', size_bytes = 8200000, bucket = 'local',
    object = 'uploads/bilal_editor/Devta-vol-1.pdf', status = 'ready',
    pages = 950, created_at = time::now() - 2h;
CREATE ingestion_job:devta_upload SET asset = uploaded_asset:devta_pdf,
    hint_title = 'Devta', hint_author = 'M. A. Rahat',
    pages = 950, size_bytes = 8200000, stage = 1, status = 'queued',
    tokens_used = 0, est_cost_usd = 0.0,
    created_by = user:bilal_editor, created_at = time::now() - 2h;
