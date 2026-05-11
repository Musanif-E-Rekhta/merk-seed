-- SurrealDB 3.x Compatible Seed Script

-- Authors
CREATE author:m_a_rahat SET name = 'M. A. Rahat', name_ur = 'ایم۔ اے۔ راحت', slug = 'm-a-rahat',
    bio = 'Urdu novelist known for thriller and suspense fiction.', is_published = true;
CREATE author:ibn_e_safi SET name = 'Ibn-e-Safi', name_ur = 'ابنِ صفی', slug = 'ibn-e-safi',
    bio = 'Pioneer of Urdu spy fiction and the Imran Series.', is_published = true;
CREATE author:mushtaq_yousufi SET name = 'Mushtaq Ahmed Yousufi', name_ur = 'مشتاق احمد یوسفی', slug = 'mushtaq-yousufi',
    bio = 'Master of Urdu satire and humour writing.', is_published = true;
CREATE author:bano_qudsia SET name = 'Bano Qudsia', name_ur = 'بانو قدسیہ', slug = 'bano-qudsia',
    bio = 'Novelist and playwright; best known for Raja Gidh.', is_published = true;
CREATE author:intizar_husain SET name = 'Intizar Husain', name_ur = 'انتظار حسین', slug = 'intizar-husain',
    bio = 'Modern Urdu fiction writer; partition memoir tradition.', is_published = true;

-- Categories + tags
CREATE category:novel SET name = 'Novel', slug = 'novel';
CREATE category:mystery SET name = 'Mystery', slug = 'mystery';
CREATE category:satire SET name = 'Satire', slug = 'satire';
CREATE category:partition SET name = 'Partition', slug = 'partition';
CREATE category:philosophical SET name = 'Philosophical', slug = 'philosophical';
CREATE tag:urdu_literature SET name = 'urdu literature', slug = 'urdu-literature';
CREATE tag:suspense SET name = 'suspense', slug = 'suspense';
CREATE tag:thriller SET name = 'thriller', slug = 'thriller';
CREATE tag:classic SET name = 'classic', slug = 'classic';

-- Sarab — published, 5 chapters
CREATE book:sarab SET title = 'Sarab', title_ur = 'سراب', slug = 'sarab',
    summary = 'Suspense novel exploring the boundary between dream and reality.',
    summary_ur = 'خواب اور حقیقت کے درمیان کی سرحد کا اسرار آمیز ناول۔',
    language = 'ur', is_published = true, page_count = 320, chapter_count = 5,
    avg_rating = 4.6, review_count = 0,
    cover_url = '/assets/covers/sarab.png',
    created_at = time::now(), updated_at = time::now();
RELATE book:sarab->wrote->author:m_a_rahat;

CREATE chapter:sarab_ch1 SET book = book:sarab, n = 1, title = 'باب اول', title_en = 'Chapter One',
    slug = 'sarab-ch-1', content = 'یہ اس کہانی کا آغاز ہے...', is_published = true,
    word_count = 4200, reading_time_mins = 17;
CREATE chapter:sarab_ch2 SET book = book:sarab, n = 2, title = 'باب دوم', title_en = 'Chapter Two',
    slug = 'sarab-ch-2', content = 'دوسرا باب...', is_published = true,
    word_count = 3800, reading_time_mins = 15;
CREATE chapter:sarab_ch3 SET book = book:sarab, n = 3, title = 'باب سوم', title_en = 'Chapter Three',
    slug = 'sarab-ch-3', content = 'تیسرا باب...', is_published = true,
    word_count = 4500, reading_time_mins = 18;
CREATE chapter:sarab_ch4 SET book = book:sarab, n = 4, title = 'باب چہارم', title_en = 'Chapter Four',
    slug = 'sarab-ch-4', content = 'چوتھا باب...', is_published = true,
    word_count = 4100, reading_time_mins = 17;
CREATE chapter:sarab_ch5 SET book = book:sarab, n = 5, title = 'باب پنجم', title_en = 'Chapter Five',
    slug = 'sarab-ch-5', content = 'پانچواں باب...', is_published = true,
    word_count = 3900, reading_time_mins = 16;

-- Sarab Ingestion-Pipeline Fixtures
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
    -- FIX: Replaced type::thing with type::record
    LET $draft_id = type::record('chapter_draft', 'srev_d' + <string>$n);
    CREATE $draft_id SET
        job = ingestion_job:sarab_review, n = $n,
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

-- Other novels in the queue
CREATE uploaded_asset:devta_pdf SET user = user:bilal_editor, filename = 'Devta-vol-1.pdf',
    mime = 'application/pdf', size_bytes = 8200000, bucket = 'local',
    object = 'uploads/bilal_editor/Devta-vol-1.pdf', status = 'ready',
    pages = 950, created_at = time::now() - 2h;
CREATE ingestion_job:devta_upload SET asset = uploaded_asset:devta_pdf,
    hint_title = 'Devta', hint_author = 'M. A. Rahat',
    pages = 950, size_bytes = 8200000, stage = 1, status = 'queued',
    tokens_used = 0, est_cost_usd = 0.0,
    created_by = user:bilal_editor, created_at = time::now() - 2h;

-- Other books
CREATE book:devta SET title = 'Devta', title_ur = 'دیوتا', slug = 'devta',
    summary = 'Mystical thriller series.', language = 'ur', is_published = true,
    page_count = 950, chapter_count = 0, avg_rating = 4.4, review_count = 0,
    created_at = time::now(), updated_at = time::now();
RELATE book:devta->wrote->author:m_a_rahat;

CREATE book:aag_ka_darya SET title = 'Aag Ka Darya', title_ur = 'آگ کا دریا', slug = 'aag-ka-darya',
    summary = 'Sweeping Urdu novel spanning centuries.', language = 'ur', is_published = true,
    page_count = 540, chapter_count = 0, avg_rating = 4.7, review_count = 0,
    created_at = time::now(), updated_at = time::now();
RELATE book:aag_ka_darya->wrote->author:bano_qudsia;

CREATE book:raja_gidh SET title = 'Raja Gidh', title_ur = 'راجا گدھ', slug = 'raja-gidh',
    summary = 'Philosophical novel on greed and morality.', language = 'ur', is_published = true,
    page_count = 480, chapter_count = 0, avg_rating = 4.8, review_count = 0,
    created_at = time::now(), updated_at = time::now();
RELATE book:raja_gidh->wrote->author:bano_qudsia;

-- Fatima — patron engagement
CREATE bookmark:fatima_sarab SET user = user:fatima_patron, book = book:sarab,
    status = 'reading', progress = 0.42, last_chapter = chapter:sarab_ch3,
    last_read_at = time::now() - 2h, created_at = time::now();
CREATE bookmark:fatima_devta SET user = user:fatima_patron, book = book:devta,
    status = 'completed', progress = 1.0, last_read_at = time::now() - 30d,
    created_at = time::now() - 60d;
CREATE highlight:fatima_h1 SET user = user:fatima_patron, chapter = chapter:sarab_ch1,
    text = 'یہ اس کہانی کا آغاز ہے', offset = 0, color = 'yellow',
    created_at = time::now() - 1h;
CREATE book_review:fatima_sarab SET user = user:fatima_patron, book = book:sarab,
    rating = 5, title = 'A modern classic', body = 'Could not put it down.',
    helpful_count = 12, created_at = time::now() - 14d, updated_at = time::now() - 14d;
CREATE reading_goal:fatima_2026 SET user = user:fatima_patron, year = 2026,
    target_count = 24, books_read = 18, created_at = time::now();
RELATE user:fatima_patron->follows->author:m_a_rahat;
RELATE user:fatima_patron->follows->author:bano_qudsia;

-- Hassan — free engagement
CREATE bookmark:hassan_sarab SET user = user:hassan_free, book = book:sarab,
    status = 'reading', progress = 0.10, last_read_at = time::now() - 1d,
    created_at = time::now() - 5d;
CREATE book_review:hassan_devta SET user = user:hassan_free, book = book:devta,
    rating = 4, title = 'Solid', body = 'Enjoyed the pacing.', helpful_count = 1,
    created_at = time::now() - 7d, updated_at = time::now() - 7d;

-- Zainab — power user with loop fix
CREATE bookmark:zainab_sarab SET user = user:zainab_power, book = book:sarab,
    status = 'completed', progress = 1.0, last_read_at = time::now() - 14d,
    created_at = time::now() - 30d;
CREATE bookmark:zainab_devta SET user = user:zainab_power, book = book:devta,
    status = 'reading', progress = 0.65, last_chapter = NONE,
    last_read_at = time::now() - 4h, created_at = time::now() - 20d;
CREATE bookmark:zainab_raja_gidh SET user = user:zainab_power, book = book:raja_gidh,
    status = 'completed', progress = 1.0, last_read_at = time::now() - 100d,
    created_at = time::now() - 200d;

-- Dynamic loop for Zainab's highlights using type::record
FOR $n IN [1,2,3,4,5] {
    LET $id = type::record("highlight", "zainab_h" + <string>$n);
    LET $chapter_id = type::record("chapter", "sarab_ch" + <string>$n);

    CREATE $id SET
        user = user:zainab_power,
        chapter = $chapter_id,
        text = 'Highlighted passage from chapter ' + <string>$n,
        offset = $n * 100,
        color = 'yellow',
        created_at = time::now() - <duration>(<string>$n + 'd');
};

CREATE book_review:zainab_sarab SET user = user:zainab_power, book = book:sarab,
    rating = 5, title = 'Re-readable', body = 'Layers reveal themselves on a second pass.',
    helpful_count = 28, created_at = time::now() - 30d, updated_at = time::now() - 30d;
CREATE collection:zainab_favourites SET user = user:zainab_power, name = 'Favourites',
    description = 'My all-time top picks.', is_public = true, created_at = time::now();
RELATE collection:zainab_favourites->collection_book->book:sarab;
RELATE collection:zainab_favourites->collection_book->book:raja_gidh;
RELATE user:zainab_power->follows->author:m_a_rahat;
RELATE user:zainab_power->follows->author:ibn_e_safi;
RELATE user:zainab_power->follows->author:bano_qudsia;