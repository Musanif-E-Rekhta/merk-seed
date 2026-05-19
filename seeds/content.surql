-- Musanif-e-Rekhta development seed
--
-- Schema is SCHEMAFULL with ASSERTs on enum fields — every field name, type,
-- and allowed value here is validated against the migrations under
-- merk-migrations/migrations/up/. Adding rows? Cross-check first.
--
-- Conventions:
--   - Relation tables (bookmark, book_review, follows, collection_book, *_vote,
--     wrote) MUST be created with RELATE — plain CREATE+`in/out` is wrong for
--     RELATION tables.
--   - chapter uses `number` (not `n`); ingestion_job.ai_provider must be one of
--     {claude, openai, google}; chapter_draft.status must be one of
--     {ok, flag, approved, rejected}; bookmark.status one of
--     {reading, readlater, completed, dropped}.
--   - Users are seeded from Rust (personas.rs) before this file runs;
--     ai_model + role + permission rows are seeded from Rust (bootstrap.rs).

-- =====================================================================
-- Authors
-- =====================================================================
CREATE author:m_a_rahat SET
    name = 'M. A. Rahat', slug = 'm-a-rahat',
    bio = 'Urdu novelist known for thriller and suspense fiction. Author of the long-running Sarab series.',
    website = 'https://example.test/m-a-rahat',
    born_at = d'1948-03-14T00:00:00Z';
CREATE author:ibn_e_safi SET
    name = 'Ibn-e-Safi', slug = 'ibn-e-safi',
    bio = 'Pioneer of Urdu spy fiction; creator of the Jasoosi Dunya and Imran Series.',
    born_at = d'1928-07-26T00:00:00Z';
CREATE author:mushtaq_yousufi SET
    name = 'Mushtaq Ahmed Yousufi', slug = 'mushtaq-yousufi',
    bio = 'Master of Urdu satire and humour. Wrote Aab-e-Gum, Zarguzasht, Khakam-ba-dahan.',
    born_at = d'1923-09-04T00:00:00Z';
CREATE author:bano_qudsia SET
    name = 'Bano Qudsia', slug = 'bano-qudsia',
    bio = 'Novelist and playwright; best known for Raja Gidh, a meditation on greed and morality.',
    born_at = d'1928-11-28T00:00:00Z';
CREATE author:intizar_husain SET
    name = 'Intizar Husain', slug = 'intizar-husain',
    bio = 'Short-story writer and novelist in the partition-memoir tradition. Wrote Basti, Aage Samandar Hai.',
    born_at = d'1923-12-21T00:00:00Z';
CREATE author:saadat_manto SET
    name = 'Saadat Hasan Manto', slug = 'saadat-manto',
    bio = 'The most controversial Urdu short-story writer of the 20th century; chronicler of Partition violence.',
    born_at = d'1912-05-11T00:00:00Z';
CREATE author:ismat_chughtai SET
    name = 'Ismat Chughtai', slug = 'ismat-chughtai',
    bio = 'Progressive writer; her short story Lihaaf was tried for obscenity in 1944.',
    born_at = d'1915-08-21T00:00:00Z';
CREATE author:qurratulain_hyder SET
    name = 'Qurratulain Hyder', slug = 'qurratulain-hyder',
    bio = 'Jnanpith Award-winning novelist; Aag Ka Darya is widely regarded as one of the great Urdu novels.',
    born_at = d'1927-01-20T00:00:00Z';
CREATE author:ashfaq_ahmed SET
    name = 'Ashfaq Ahmed', slug = 'ashfaq-ahmed',
    bio = 'Playwright, broadcaster, and short-story writer; the Sufi-leaning Zaavia trilogy made him a household name.',
    born_at = d'1925-08-22T00:00:00Z';
CREATE author:abdullah_hussain SET
    name = 'Abdullah Hussain', slug = 'abdullah-hussain',
    bio = 'Author of Udas Naslein (The Weary Generations), an epic on pre-Partition Punjab.',
    born_at = d'1931-08-14T00:00:00Z';
CREATE author:shaukat_siddiqui SET
    name = 'Shaukat Siddiqui', slug = 'shaukat-siddiqui',
    bio = 'Novelist of urban Pakistan; Khuda Ki Basti remains a classroom staple.',
    born_at = d'1923-03-20T00:00:00Z';
CREATE author:parveen_shakir SET
    name = 'Parveen Shakir', slug = 'parveen-shakir',
    bio = 'Poet whose collection Khushbu reshaped Urdu women\'s poetry in the late 20th century.',
    born_at = d'1952-11-24T00:00:00Z';

-- =====================================================================
-- Publishers
-- =====================================================================
CREATE publisher:ferozsons   SET name = 'Ferozsons',                 website = 'https://example.test/ferozsons',  country = 'PK';
CREATE publisher:sang_e_meel SET name = 'Sang-e-Meel Publications', website = 'https://example.test/sangemeel',   country = 'PK';
CREATE publisher:oxford_pk   SET name = 'Oxford University Press Pakistan', website = 'https://example.test/oup-pk', country = 'PK';
CREATE publisher:ilqa        SET name = 'Ilqa Publications',         country = 'PK';
CREATE publisher:maktaba     SET name = 'Maktaba-e-Daniyal',         country = 'PK';

-- =====================================================================
-- Categories  (with self-parent hierarchy)
-- =====================================================================
CREATE category:fiction        SET name = 'Fiction',        slug = 'fiction',
    description = 'Imaginative prose: novels, short stories, novellas.';
CREATE category:novel          SET name = 'Novel',          slug = 'novel',          parent = category:fiction;
CREATE category:short_story    SET name = 'Short Story',    slug = 'short-story',    parent = category:fiction;
CREATE category:mystery        SET name = 'Mystery',        slug = 'mystery',        parent = category:fiction,
    description = 'Detective fiction, spy thrillers, suspense.';
CREATE category:partition      SET name = 'Partition',      slug = 'partition',      parent = category:fiction,
    description = 'Literature dealing with the 1947 partition of British India.';
CREATE category:satire         SET name = 'Satire',         slug = 'satire',         parent = category:fiction;
CREATE category:philosophical  SET name = 'Philosophical',  slug = 'philosophical',  parent = category:fiction;
CREATE category:nonfiction     SET name = 'Non-fiction',    slug = 'nonfiction';
CREATE category:memoir         SET name = 'Memoir',         slug = 'memoir',         parent = category:nonfiction;
CREATE category:essays         SET name = 'Essays',         slug = 'essays',         parent = category:nonfiction;
CREATE category:poetry         SET name = 'Poetry',         slug = 'poetry';
CREATE category:ghazal         SET name = 'Ghazal',         slug = 'ghazal',         parent = category:poetry;

-- =====================================================================
-- Tags
-- =====================================================================
CREATE tag:urdu_literature SET name = 'urdu literature', slug = 'urdu-literature';
CREATE tag:suspense        SET name = 'suspense',        slug = 'suspense';
CREATE tag:thriller        SET name = 'thriller',        slug = 'thriller';
CREATE tag:classic         SET name = 'classic',         slug = 'classic';
CREATE tag:romance         SET name = 'romance',         slug = 'romance';
CREATE tag:family          SET name = 'family',          slug = 'family';
CREATE tag:war             SET name = 'war',             slug = 'war';
CREATE tag:society         SET name = 'society',         slug = 'society';
CREATE tag:women           SET name = 'women',           slug = 'women';
CREATE tag:partition_lit   SET name = 'partition lit',   slug = 'partition-lit';
CREATE tag:sufi            SET name = 'sufi',            slug = 'sufi';
CREATE tag:urban           SET name = 'urban',           slug = 'urban';
CREATE tag:rural           SET name = 'rural',           slug = 'rural';
CREATE tag:supernatural    SET name = 'supernatural',    slug = 'supernatural';
CREATE tag:detective       SET name = 'detective',       slug = 'detective';
CREATE tag:dark            SET name = 'dark',            slug = 'dark';
CREATE tag:mystical        SET name = 'mystical',        slug = 'mystical';
CREATE tag:comedic         SET name = 'comedic',         slug = 'comedic';
CREATE tag:postcolonial    SET name = 'post-colonial',   slug = 'post-colonial';
CREATE tag:translated      SET name = 'translated',      slug = 'translated';

-- =====================================================================
-- Books
-- =====================================================================
CREATE book:sarab SET
    title = 'Sarab', slug = 'sarab', isbn = '978-969-35-1234-5',
    summary = 'A suspense novel exploring the boundary between dream and reality.',
    description = 'A retired psychiatrist in Karachi begins receiving letters from a patient he never treated. Each letter brings a fragment of a buried memory until the boundary between the doctor\'s past and his present collapses entirely.',
    cover_url = '/assets/covers/sarab.png',
    page_count = 320, language = 'ur',
    published_at = d'2014-05-12T00:00:00Z',
    publisher = publisher:ferozsons,
    categories = [category:novel, category:mystery],
    tags = [tag:urdu_literature, tag:suspense, tag:thriller, tag:urban, tag:classic],
    avg_rating = 4.6, review_count = 3, chapter_count = 8,
    rating_dist = {},
    is_published = true, visibility = 'public',
    featured_until    = time::now() + 14d,
    featured_eyebrow  = 'Editor\'s Pick',
    featured_headline = 'A Karachi noir for the streaming age',
    featured_blurb    = 'Five hundred pages of building dread, recommended by Bilal.';

CREATE book:devta SET
    title = 'Devta', slug = 'devta', isbn = '978-969-35-5678-9',
    summary = 'A mystical thriller series spanning decades.',
    description = 'Farhad Ali Taimur discovers he can read minds, and from that moment he is both the prey and the predator of every secret society in the subcontinent.',
    cover_url = '/assets/covers/devta.png',
    page_count = 950, language = 'ur',
    published_at = d'1977-01-01T00:00:00Z',
    publisher = publisher:ferozsons,
    categories = [category:novel, category:mystery],
    tags = [tag:urdu_literature, tag:thriller, tag:supernatural, tag:mystical, tag:classic],
    avg_rating = 4.4, review_count = 2, chapter_count = 0,
    rating_dist = {},
    is_published = true, visibility = 'public';

CREATE book:aag_ka_darya SET
    title = 'Aag Ka Darya', slug = 'aag-ka-darya', isbn = '978-969-35-2222-1',
    summary = 'A sweeping novel spanning 2500 years of subcontinental history.',
    description = 'From the time of the Buddha to post-Partition migration, four characters reappear across the centuries, each iteration asking what it means to belong to a place.',
    cover_url = '/assets/covers/aag_ka_darya.png',
    page_count = 540, language = 'ur',
    published_at = d'1959-01-01T00:00:00Z',
    publisher = publisher:sang_e_meel,
    categories = [category:novel, category:partition, category:philosophical],
    tags = [tag:urdu_literature, tag:classic, tag:partition_lit, tag:postcolonial],
    avg_rating = 4.7, review_count = 2, chapter_count = 0,
    rating_dist = {},
    is_published = true, visibility = 'public';

CREATE book:raja_gidh SET
    title = 'Raja Gidh', slug = 'raja-gidh', isbn = '978-969-35-3333-2',
    summary = 'A philosophical novel on greed (haraam) and morality.',
    description = 'Set on the Punjab University campus, four students collide in a love quadrangle that becomes a meditation on what nourishes a soul and what poisons it.',
    cover_url = '/assets/covers/raja_gidh.png',
    page_count = 480, language = 'ur',
    published_at = d'1981-01-01T00:00:00Z',
    publisher = publisher:sang_e_meel,
    categories = [category:novel, category:philosophical],
    tags = [tag:urdu_literature, tag:classic, tag:society, tag:dark, tag:sufi],
    avg_rating = 4.8, review_count = 2, chapter_count = 0,
    rating_dist = {},
    is_published = true, visibility = 'public';

CREATE book:udas_naslein SET
    title = 'Udas Naslein', slug = 'udas-naslein', isbn = '978-969-35-4444-3',
    summary = 'The Weary Generations — pre-Partition Punjab through one family\'s eyes.',
    description = 'Naim Ahmed Khan returns from the trenches of World War I to a Punjab on the verge of breaking apart. Three generations carry the weight of empires that do not love them.',
    cover_url = '/assets/covers/udas_naslein.png',
    page_count = 624, language = 'ur',
    published_at = d'1963-01-01T00:00:00Z',
    publisher = publisher:sang_e_meel,
    categories = [category:novel, category:partition],
    tags = [tag:urdu_literature, tag:classic, tag:war, tag:partition_lit, tag:rural],
    avg_rating = 4.5, review_count = 1, chapter_count = 0,
    rating_dist = {},
    is_published = true, visibility = 'public';

CREATE book:khuda_ki_basti SET
    title = 'Khuda Ki Basti', slug = 'khuda-ki-basti', isbn = '978-969-35-5555-4',
    summary = 'A young boy\'s descent into the slums of post-Partition Karachi.',
    description = 'Nausha grows up in a city that promises everything and gives nothing; survival is its own moral compromise.',
    page_count = 392, language = 'ur',
    published_at = d'1957-01-01T00:00:00Z',
    publisher = publisher:maktaba,
    categories = [category:novel, category:partition],
    tags = [tag:urdu_literature, tag:classic, tag:urban, tag:partition_lit, tag:dark],
    avg_rating = 4.3, review_count = 0, chapter_count = 0,
    rating_dist = {},
    is_published = true, visibility = 'public';

CREATE book:basti SET
    title = 'Basti', slug = 'basti', isbn = '978-969-35-6666-5',
    summary = 'Memory, displacement, and a boyhood town that becomes Pakistan.',
    description = 'Zakir is a history teacher in 1971 Lahore, haunted by Rupnagar — the village he left behind in 1947 and revisits only in dreams.',
    page_count = 280, language = 'ur',
    published_at = d'1979-01-01T00:00:00Z',
    publisher = publisher:oxford_pk,
    categories = [category:novel, category:partition, category:philosophical],
    tags = [tag:urdu_literature, tag:classic, tag:partition_lit, tag:postcolonial, tag:translated],
    avg_rating = 4.6, review_count = 1, chapter_count = 0,
    rating_dist = {},
    is_published = true, visibility = 'public';

CREATE book:aab_e_gum SET
    title = 'Aab-e-Gum', slug = 'aab-e-gum', isbn = '978-969-35-7777-6',
    summary = 'Five autobiographical essays from a master of Urdu humour.',
    description = 'Yousufi turns the Karachi of his arrival into a comic universe — bankers, calligraphers, in-laws, and the long shadow of a missing bride.',
    page_count = 470, language = 'ur',
    published_at = d'1990-01-01T00:00:00Z',
    publisher = publisher:sang_e_meel,
    categories = [category:essays, category:satire],
    tags = [tag:urdu_literature, tag:classic, tag:comedic, tag:society],
    avg_rating = 4.9, review_count = 1, chapter_count = 0,
    rating_dist = {},
    is_published = true, visibility = 'public';

CREATE book:zarguzasht SET
    title = 'Zarguzasht', slug = 'zarguzasht', isbn = '978-969-35-8888-7',
    summary = 'A banker\'s tour through three decades of Karachi.',
    page_count = 312, language = 'ur',
    published_at = d'1976-01-01T00:00:00Z',
    publisher = publisher:sang_e_meel,
    categories = [category:essays, category:memoir, category:satire],
    tags = [tag:urdu_literature, tag:comedic, tag:urban],
    avg_rating = 4.8, review_count = 0, chapter_count = 0,
    rating_dist = {},
    is_published = true, visibility = 'public';

CREATE book:lihaaf SET
    title = 'Lihaaf and Other Stories', slug = 'lihaaf', isbn = '978-969-35-9999-8',
    summary = 'A collection anchored by Chughtai\'s notorious 1942 short story.',
    description = 'Five short stories including Lihaaf, Chauthi Ka Joda, and Nanhi Ki Naani — domestic interiors rendered in a language so plain it took an obscenity trial to notice it.',
    page_count = 196, language = 'ur',
    published_at = d'1942-01-01T00:00:00Z',
    publisher = publisher:oxford_pk,
    categories = [category:short_story],
    tags = [tag:urdu_literature, tag:classic, tag:women, tag:society],
    avg_rating = 4.5, review_count = 1, chapter_count = 0,
    rating_dist = {},
    is_published = true, visibility = 'public';

CREATE book:khol_do SET
    title = 'Khol Do', slug = 'khol-do', isbn = '978-969-35-0001-0',
    summary = 'A single short story — and an indictment of what 1947 broke in people.',
    description = 'Two pages. A father searches for his daughter Sakina in a refugee camp. The doctor enters. The doctor says, "khol do" — open it. She opens her shalwar.',
    page_count = 8, language = 'ur',
    published_at = d'1948-01-01T00:00:00Z',
    publisher = publisher:maktaba,
    categories = [category:short_story, category:partition],
    tags = [tag:urdu_literature, tag:classic, tag:partition_lit, tag:dark, tag:women],
    avg_rating = 4.7, review_count = 0, chapter_count = 0,
    rating_dist = {},
    is_published = true, visibility = 'public';

CREATE book:imran_jasoosi SET
    title = 'Khofnak Imarat', slug = 'khofnak-imarat', isbn = '978-969-35-0002-7',
    summary = 'Ibn-e-Safi\'s Imran takes on a haunted mansion outside Karachi.',
    page_count = 184, language = 'ur',
    published_at = d'1955-01-01T00:00:00Z',
    publisher = publisher:ferozsons,
    categories = [category:short_story, category:mystery],
    tags = [tag:urdu_literature, tag:detective, tag:supernatural, tag:classic],
    avg_rating = 4.2, review_count = 0, chapter_count = 0,
    rating_dist = {},
    is_published = true, visibility = 'public';

CREATE book:zaavia SET
    title = 'Zaavia', slug = 'zaavia', isbn = '978-969-35-0003-4',
    summary = 'A three-volume sequence of Sufi-inflected reflections from PTV radio.',
    page_count = 388, language = 'ur',
    published_at = d'1993-01-01T00:00:00Z',
    publisher = publisher:sang_e_meel,
    categories = [category:essays],
    tags = [tag:urdu_literature, tag:sufi, tag:mystical, tag:philosophical],
    avg_rating = 4.7, review_count = 0, chapter_count = 0,
    rating_dist = {},
    is_published = true, visibility = 'public';

-- An in-progress draft (visibility = unlisted, not published yet)
CREATE book:manto_collected SET
    title = 'Manto: Collected Sketches', slug = 'manto-collected', isbn = '978-969-35-0004-1',
    summary = 'A working draft — biographical sketches collected from Manto\'s magazine work.',
    page_count = 0, language = 'ur',
    publisher = publisher:ilqa,
    categories = [category:essays, category:memoir],
    tags = [tag:urdu_literature, tag:translated],
    review_count = 0, chapter_count = 0, rating_dist = {},
    is_published = false, visibility = 'unlisted';

-- A scheduled publish (visibility public, but not is_published yet)
CREATE book:parveen_khushbu SET
    title = 'Khushbu (annotated)', slug = 'khushbu-annotated', isbn = '978-969-35-0005-8',
    summary = 'Parveen Shakir\'s 1976 collection with editor\'s annotations.',
    page_count = 152, language = 'ur',
    publisher = publisher:oxford_pk,
    categories = [category:poetry, category:ghazal],
    tags = [tag:urdu_literature, tag:classic, tag:women],
    review_count = 0, chapter_count = 0, rating_dist = {},
    is_published = false, visibility = 'public',
    scheduled_publish_at = time::now() + 21d;

-- =====================================================================
-- Wrote edges (author -> book), role-coded
-- =====================================================================
RELATE author:m_a_rahat        -> wrote -> book:sarab;
RELATE author:m_a_rahat        -> wrote -> book:devta;
RELATE author:qurratulain_hyder-> wrote -> book:aag_ka_darya;
RELATE author:bano_qudsia      -> wrote -> book:raja_gidh;
RELATE author:abdullah_hussain -> wrote -> book:udas_naslein;
RELATE author:shaukat_siddiqui -> wrote -> book:khuda_ki_basti;
RELATE author:intizar_husain   -> wrote -> book:basti;
RELATE author:mushtaq_yousufi  -> wrote -> book:aab_e_gum;
RELATE author:mushtaq_yousufi  -> wrote -> book:zarguzasht;
RELATE author:ismat_chughtai   -> wrote -> book:lihaaf;
RELATE author:saadat_manto     -> wrote -> book:khol_do;
RELATE author:ibn_e_safi       -> wrote -> book:imran_jasoosi;
RELATE author:ashfaq_ahmed     -> wrote -> book:zaavia;
RELATE author:saadat_manto     -> wrote -> book:manto_collected SET role = 'author';
RELATE author:bilal_editor_placeholder -> wrote -> book:manto_collected; -- intentionally nonexistent to test resolver tolerance
RELATE author:parveen_shakir   -> wrote -> book:parveen_khushbu;

-- =====================================================================
-- Chapters
-- =====================================================================
-- Sarab: 8 chapters, fully populated.
CREATE chapter:sarab_ch1 SET
    book = book:sarab, number = 1, title = 'باب اول — خط',
    slug = 'sarab-ch-1',
    content = '# باب اول\n\nڈاکٹر سہیل کی صبح ایک معمولی صبح کی طرح شروع ہوئی۔ ڈاک میز پر پڑی تھی، چائے کا کپ آدھا پی چکا تھا، اور باہر بارش ہلکی ہلکی برس رہی تھی۔ اس نے سب سے اوپر والا لفافہ اٹھایا...',
    content_format = 'markdown',
    summary = 'A retired psychiatrist receives an unsigned letter referencing a patient who never existed in his files.',
    meta_description = 'Chapter 1 of Sarab — the first letter arrives.',
    word_count = 4220, reading_time_mins = 17,
    avg_rating = 4.5, review_count = 1, is_published = true,
    published_at = d'2014-05-12T00:00:00Z',
    confidence = 0.98;
CREATE chapter:sarab_ch2 SET
    book = book:sarab, number = 2, title = 'باب دوم — یاد',
    slug = 'sarab-ch-2',
    content = '# باب دوم\n\nرات کی خاموشی میں سہیل کو پہلی بار وہ آواز یاد آئی...',
    content_format = 'markdown',
    summary = 'A buried memory surfaces about a session from 1989.',
    word_count = 3810, reading_time_mins = 16,
    avg_rating = 4.6, review_count = 1, is_published = true,
    published_at = d'2014-05-12T00:00:00Z',
    confidence = 0.97;
CREATE chapter:sarab_ch3 SET
    book = book:sarab, number = 3, title = 'باب سوم — نام',
    slug = 'sarab-ch-3',
    content = '# باب سوم\n\nجس نام پر اب تک شک تھا، وہ نام اب صفحے پر تھا...',
    content_format = 'markdown',
    summary = 'The patient\'s name appears on a hospital admission record that should not exist.',
    word_count = 4510, reading_time_mins = 19,
    avg_rating = 4.4, review_count = 0, is_published = true,
    published_at = d'2014-05-12T00:00:00Z',
    confidence = 0.94;
CREATE chapter:sarab_ch4 SET
    book = book:sarab, number = 4, title = 'باب چہارم — کھڑکی',
    slug = 'sarab-ch-4',
    content = '# باب چہارم\n\nسامنے والے اپارٹمنٹ کی کھڑکی میں روشنی جل بجھ رہی تھی...',
    content_format = 'markdown',
    summary = 'A flickering window across the street starts repeating a Morse-like pattern.',
    word_count = 4120, reading_time_mins = 17,
    avg_rating = 4.5, review_count = 0, is_published = true,
    published_at = d'2014-05-12T00:00:00Z',
    confidence = 0.96;
CREATE chapter:sarab_ch5 SET
    book = book:sarab, number = 5, title = 'باب پنجم — ملاقات',
    slug = 'sarab-ch-5',
    content = '# باب پنجم\n\nملاقات کے لیے جو وقت طے ہوا تھا، وہ گزر چکا تھا...',
    content_format = 'markdown',
    summary = 'The doctor finally meets the letter-writer, and recognises him from a face he has only seen in a recurring dream.',
    word_count = 3950, reading_time_mins = 17,
    avg_rating = 4.8, review_count = 1, is_published = true,
    published_at = d'2014-05-12T00:00:00Z',
    confidence = 0.99;
CREATE chapter:sarab_ch6 SET
    book = book:sarab, number = 6, title = 'باب ششم — فائل',
    slug = 'sarab-ch-6',
    content = '# باب ششم\n\nکلینک کے تہہ خانے میں پرانی فائلیں دھول کھا رہی تھیں...',
    content_format = 'markdown',
    summary = 'In the basement of his old clinic, a single misfiled folder holds a session transcript from 1989.',
    word_count = 4380, reading_time_mins = 18,
    is_published = true,
    published_at = d'2014-05-12T00:00:00Z',
    confidence = 0.95;
CREATE chapter:sarab_ch7 SET
    book = book:sarab, number = 7, title = 'باب ہفتم — سرحد',
    slug = 'sarab-ch-7',
    content = '# باب ہفتم\n\nاب وہ نہیں جانتا تھا کہ کون سی یاد اس کی ہے اور کون سی نہیں...',
    content_format = 'markdown',
    summary = 'The boundary between Sohail\'s memory and the patient\'s collapses.',
    word_count = 4720, reading_time_mins = 20,
    is_published = true,
    published_at = d'2014-05-12T00:00:00Z',
    confidence = 0.93;
CREATE chapter:sarab_ch8 SET
    book = book:sarab, number = 8, title = 'باب ہشتم — آخری خط',
    slug = 'sarab-ch-8',
    content = '# باب ہشتم\n\nآخری خط کا لفافہ خالی تھا...',
    content_format = 'markdown',
    summary = 'The final letter arrives empty. Or it arrives addressed in his own handwriting. He cannot tell.',
    word_count = 3640, reading_time_mins = 15,
    is_published = true,
    published_at = d'2014-05-12T00:00:00Z',
    confidence = 0.98;

-- Update sarab chapter count to reflect the 8 chapters above
UPDATE book:sarab SET chapter_count = 8;

-- Basti: 4 chapters (smaller sample so other books also have content)
CREATE chapter:basti_ch1 SET
    book = book:basti, number = 1, title = 'روپ نگر',
    slug = 'basti-ch-1',
    content = '# روپ نگر\n\nذاکر کو اپنا گاؤں خواب میں نظر آیا — وہی نیلا کنواں، وہی بوڑھا برگد...',
    content_format = 'markdown', summary = 'Zakir dreams of Rupnagar.',
    word_count = 3120, reading_time_mins = 13, is_published = true,
    published_at = d'1979-01-01T00:00:00Z';
CREATE chapter:basti_ch2 SET
    book = book:basti, number = 2, title = 'بٹوارہ',
    slug = 'basti-ch-2',
    content = '# بٹوارہ\n\nسامان باندھتے ہوئے ماں نے کہا، صرف ایک دن کا قیام ہے...',
    content_format = 'markdown', summary = '1947. A one-day journey turns into a lifetime.',
    word_count = 3540, reading_time_mins = 15, is_published = true,
    published_at = d'1979-01-01T00:00:00Z';
CREATE chapter:basti_ch3 SET
    book = book:basti, number = 3, title = '۱۹۷۱',
    slug = 'basti-ch-3',
    content = '# ۱۹۷۱\n\nلاہور کا آسمان اب راکھ کی طرح تھا...',
    content_format = 'markdown', summary = 'A second partition — this one in 1971.',
    word_count = 4080, reading_time_mins = 17, is_published = true,
    published_at = d'1979-01-01T00:00:00Z';
CREATE chapter:basti_ch4 SET
    book = book:basti, number = 4, title = 'واپسی',
    slug = 'basti-ch-4',
    content = '# واپسی\n\nاب لوٹنے کے لیے بھی کوئی جگہ نہیں بچی تھی...',
    content_format = 'markdown', summary = 'There is nowhere left to return to.',
    word_count = 2920, reading_time_mins = 12, is_published = true,
    published_at = d'1979-01-01T00:00:00Z';
UPDATE book:basti SET chapter_count = 4;

-- Raja Gidh: 3 sample chapters
CREATE chapter:raja_gidh_ch1 SET
    book = book:raja_gidh, number = 1, title = 'پنجاب یونیورسٹی',
    slug = 'raja-gidh-ch-1',
    content = '# پنجاب یونیورسٹی\n\nسوشیولوجی کی کلاس میں پہلی بار سیمی شاہ نظر آئی...',
    content_format = 'markdown', summary = 'Qayyum first sees Seemi Shah in a sociology lecture.',
    word_count = 3760, reading_time_mins = 16, is_published = true;
CREATE chapter:raja_gidh_ch2 SET
    book = book:raja_gidh, number = 2, title = 'حرام',
    slug = 'raja-gidh-ch-2',
    content = '# حرام\n\nراجا گدھ کا کہنا تھا کہ حرام کا خمیر نسلوں تک سفر کرتا ہے...',
    content_format = 'markdown', summary = 'The legend of the vulture king and the inheritance of haraam.',
    word_count = 4220, reading_time_mins = 18, is_published = true;
CREATE chapter:raja_gidh_ch3 SET
    book = book:raja_gidh, number = 3, title = 'انتظار',
    slug = 'raja-gidh-ch-3',
    content = '# انتظار\n\nسیمی کا انتظار اب ایک عادت بن چکا تھا...',
    content_format = 'markdown', summary = 'Waiting becomes a habit.',
    word_count = 3580, reading_time_mins = 15, is_published = true;
UPDATE book:raja_gidh SET chapter_count = 3;

-- =====================================================================
-- Bookmarks  (RELATION user -> book)
-- =====================================================================
-- Fatima: 5 bookmarks across statuses
RELATE user:fatima_patron -> bookmark -> book:sarab SET
    status = 'reading', progress = 134, progress_pct = 41.9,
    last_chapter = chapter:sarab_ch3, last_offset = 1820,
    last_read_at = time::now() - 2h, started_at = time::now() - 10d;
RELATE user:fatima_patron -> bookmark -> book:devta SET
    status = 'completed', progress = 950, progress_pct = 100,
    completed_at = time::now() - 30d, last_read_at = time::now() - 30d,
    started_at = time::now() - 120d;
RELATE user:fatima_patron -> bookmark -> book:aab_e_gum SET
    status = 'reading', progress = 88, progress_pct = 18.7,
    last_read_at = time::now() - 1d, started_at = time::now() - 3d;
RELATE user:fatima_patron -> bookmark -> book:raja_gidh SET
    status = 'readlater', notes = 'Re-read after Sarab.';
RELATE user:fatima_patron -> bookmark -> book:basti SET
    status = 'dropped', progress = 40, progress_pct = 14.3,
    notes = 'Too heavy this season. Will return.',
    started_at = time::now() - 60d, last_read_at = time::now() - 45d;

-- Hassan: 3 bookmarks
RELATE user:hassan_free -> bookmark -> book:sarab SET
    status = 'reading', progress = 32, progress_pct = 10.0,
    last_chapter = chapter:sarab_ch1,
    last_read_at = time::now() - 1d, started_at = time::now() - 5d;
RELATE user:hassan_free -> bookmark -> book:imran_jasoosi SET
    status = 'completed', progress = 184, progress_pct = 100,
    completed_at = time::now() - 10d, started_at = time::now() - 15d;
RELATE user:hassan_free -> bookmark -> book:khol_do SET
    status = 'completed', progress = 8, progress_pct = 100,
    completed_at = time::now() - 2d;

-- Zainab: 6 bookmarks (power user)
RELATE user:zainab_power -> bookmark -> book:sarab SET
    status = 'completed', progress = 320, progress_pct = 100,
    completed_at = time::now() - 14d, started_at = time::now() - 30d;
RELATE user:zainab_power -> bookmark -> book:devta SET
    status = 'reading', progress = 617, progress_pct = 65.0,
    last_chapter = NONE, last_read_at = time::now() - 4h,
    started_at = time::now() - 20d;
RELATE user:zainab_power -> bookmark -> book:raja_gidh SET
    status = 'completed', progress = 480, progress_pct = 100,
    completed_at = time::now() - 100d, started_at = time::now() - 200d;
RELATE user:zainab_power -> bookmark -> book:aag_ka_darya SET
    status = 'completed', progress = 540, progress_pct = 100,
    completed_at = time::now() - 60d;
RELATE user:zainab_power -> bookmark -> book:udas_naslein SET
    status = 'reading', progress = 380, progress_pct = 60.9,
    last_read_at = time::now() - 8h, started_at = time::now() - 12d;
RELATE user:zainab_power -> bookmark -> book:lihaaf SET
    status = 'readlater';

-- Aaliya (admin reads too)
RELATE user:aaliya_admin -> bookmark -> book:sarab SET
    status = 'completed', progress = 320, progress_pct = 100,
    completed_at = time::now() - 5d;
RELATE user:aaliya_admin -> bookmark -> book:zaavia SET
    status = 'reading', progress = 120, progress_pct = 30.9,
    last_read_at = time::now() - 1d;

-- Bilal (editor) — reading what he's edited
RELATE user:bilal_editor -> bookmark -> book:sarab SET
    status = 'reading', progress = 220, progress_pct = 68.8,
    last_chapter = chapter:sarab_ch6, last_read_at = time::now() - 3h;
RELATE user:bilal_editor -> bookmark -> book:basti SET
    status = 'completed', progress = 280, progress_pct = 100,
    completed_at = time::now() - 7d;

-- Omar (unverified, lapsed Mariam): minimal but exists
RELATE user:omar_unverified -> bookmark -> book:khol_do SET status = 'readlater';
RELATE user:mariam_lapsed -> bookmark -> book:sarab SET
    status = 'dropped', progress = 12, progress_pct = 3.7,
    last_read_at = time::now() - 180d, started_at = time::now() - 200d;

-- =====================================================================
-- Reading sessions
-- =====================================================================
CREATE reading_session:fatima_s1 SET user = user:fatima_patron, book = book:sarab,
    chapter = chapter:sarab_ch3, started_at = time::now() - 2h - 35m,
    ended_at = time::now() - 2h, duration_mins = 35,
    page_start = 110, page_end = 134, device = 'web';
CREATE reading_session:fatima_s2 SET user = user:fatima_patron, book = book:sarab,
    chapter = chapter:sarab_ch2, started_at = time::now() - 1d - 45m,
    ended_at = time::now() - 1d, duration_mins = 45,
    page_start = 60, page_end = 110, device = 'mobile';
CREATE reading_session:fatima_s3 SET user = user:fatima_patron, book = book:aab_e_gum,
    started_at = time::now() - 1d - 25m, ended_at = time::now() - 1d,
    duration_mins = 25, page_start = 50, page_end = 88, device = 'ereader';
CREATE reading_session:hassan_s1 SET user = user:hassan_free, book = book:sarab,
    chapter = chapter:sarab_ch1, started_at = time::now() - 1d - 20m,
    ended_at = time::now() - 1d, duration_mins = 20,
    page_start = 0, page_end = 32, device = 'mobile';
CREATE reading_session:hassan_s2 SET user = user:hassan_free, book = book:khol_do,
    started_at = time::now() - 2d - 12m, ended_at = time::now() - 2d,
    duration_mins = 12, page_start = 0, page_end = 8, device = 'web';
CREATE reading_session:zainab_s1 SET user = user:zainab_power, book = book:devta,
    started_at = time::now() - 4h - 90m, ended_at = time::now() - 4h,
    duration_mins = 90, page_start = 540, page_end = 617, device = 'web';
CREATE reading_session:zainab_s2 SET user = user:zainab_power, book = book:udas_naslein,
    started_at = time::now() - 8h - 60m, ended_at = time::now() - 8h,
    duration_mins = 60, page_start = 320, page_end = 380, device = 'ereader';
CREATE reading_session:zainab_s3 SET user = user:zainab_power, book = book:sarab,
    chapter = chapter:sarab_ch8, started_at = time::now() - 14d - 40m,
    ended_at = time::now() - 14d, duration_mins = 40,
    page_start = 290, page_end = 320, device = 'web';
CREATE reading_session:aaliya_s1 SET user = user:aaliya_admin, book = book:zaavia,
    started_at = time::now() - 1d - 30m, ended_at = time::now() - 1d,
    duration_mins = 30, page_start = 90, page_end = 120, device = 'mobile';
CREATE reading_session:bilal_s1 SET user = user:bilal_editor, book = book:sarab,
    chapter = chapter:sarab_ch6, started_at = time::now() - 3h - 55m,
    ended_at = time::now() - 3h, duration_mins = 55,
    page_start = 178, page_end = 220, device = 'web';

-- =====================================================================
-- Reading goals
-- =====================================================================
CREATE reading_goal:fatima_2026   SET user = user:fatima_patron, year = 2026, target = 24, completed = 18;
CREATE reading_goal:zainab_2026   SET user = user:zainab_power,  year = 2026, target = 50, completed = 31;
CREATE reading_goal:hassan_2026   SET user = user:hassan_free,   year = 2026, target = 10, completed = 3;
CREATE reading_goal:aaliya_2026   SET user = user:aaliya_admin,  year = 2026, target = 12, completed = 7;
CREATE reading_goal:bilal_2026    SET user = user:bilal_editor,  year = 2026, target = 20, completed = 14;
CREATE reading_goal:fatima_2025   SET user = user:fatima_patron, year = 2025, target = 20, completed = 22;
CREATE reading_goal:zainab_2025   SET user = user:zainab_power,  year = 2025, target = 40, completed = 44;

-- =====================================================================
-- Collections
-- =====================================================================
CREATE collection:zainab_favourites SET
    user = user:zainab_power, name = 'Favourites',
    description = 'My all-time top picks.',
    cover_url = '/assets/collections/zainab_favs.png',
    is_public = true;
CREATE collection:zainab_partition SET
    user = user:zainab_power, name = 'Partition reading list',
    description = 'Novels and stories about 1947, in chronological order of setting.',
    is_public = true;
CREATE collection:zainab_humour SET
    user = user:zainab_power, name = 'Urdu humour',
    description = 'When I need to laugh.', is_public = false;
CREATE collection:fatima_thrillers SET
    user = user:fatima_patron, name = 'Karachi thrillers',
    description = 'Suspense set in or about Karachi.',
    is_public = true;
CREATE collection:fatima_reread SET
    user = user:fatima_patron, name = 'Worth re-reading',
    is_public = false;
CREATE collection:bilal_editor_picks SET
    user = user:bilal_editor, name = 'Editor\'s picks',
    description = 'Curated by Bilal for the homepage carousel.',
    cover_url = '/assets/collections/editor_picks.png',
    is_public = true;
CREATE collection:aaliya_admin_starter SET
    user = user:aaliya_admin, name = 'New-reader starter pack',
    description = 'Five short books to ease into Urdu literature.',
    is_public = true;

-- collection_book RELATEs (with positions)
RELATE collection:zainab_favourites -> collection_book -> book:sarab           SET position = 1, note = 'The reason I joined.';
RELATE collection:zainab_favourites -> collection_book -> book:raja_gidh       SET position = 2;
RELATE collection:zainab_favourites -> collection_book -> book:aab_e_gum       SET position = 3, note = 'Yousufi for the soul.';
RELATE collection:zainab_favourites -> collection_book -> book:aag_ka_darya    SET position = 4;
RELATE collection:zainab_partition  -> collection_book -> book:udas_naslein    SET position = 1;
RELATE collection:zainab_partition  -> collection_book -> book:khuda_ki_basti  SET position = 2;
RELATE collection:zainab_partition  -> collection_book -> book:basti           SET position = 3;
RELATE collection:zainab_partition  -> collection_book -> book:khol_do         SET position = 4;
RELATE collection:zainab_humour     -> collection_book -> book:aab_e_gum       SET position = 1;
RELATE collection:zainab_humour     -> collection_book -> book:zarguzasht      SET position = 2;
RELATE collection:fatima_thrillers  -> collection_book -> book:sarab           SET position = 1;
RELATE collection:fatima_thrillers  -> collection_book -> book:devta           SET position = 2;
RELATE collection:fatima_thrillers  -> collection_book -> book:imran_jasoosi   SET position = 3;
RELATE collection:fatima_reread     -> collection_book -> book:sarab           SET position = 1;
RELATE collection:fatima_reread     -> collection_book -> book:devta           SET position = 2;
RELATE collection:bilal_editor_picks-> collection_book -> book:sarab           SET position = 1, note = 'Anchor of the homepage banner this month.';
RELATE collection:bilal_editor_picks-> collection_book -> book:basti           SET position = 2;
RELATE collection:bilal_editor_picks-> collection_book -> book:zaavia          SET position = 3;
RELATE collection:aaliya_admin_starter -> collection_book -> book:khol_do      SET position = 1, note = 'Two pages, a lifetime.';
RELATE collection:aaliya_admin_starter -> collection_book -> book:lihaaf       SET position = 2;
RELATE collection:aaliya_admin_starter -> collection_book -> book:imran_jasoosi SET position = 3;

-- =====================================================================
-- Follows  (user -> author)
-- =====================================================================
RELATE user:fatima_patron -> follows -> author:m_a_rahat;
RELATE user:fatima_patron -> follows -> author:bano_qudsia;
RELATE user:fatima_patron -> follows -> author:mushtaq_yousufi;
RELATE user:fatima_patron -> follows -> author:intizar_husain;

RELATE user:zainab_power  -> follows -> author:m_a_rahat;
RELATE user:zainab_power  -> follows -> author:ibn_e_safi;
RELATE user:zainab_power  -> follows -> author:bano_qudsia;
RELATE user:zainab_power  -> follows -> author:mushtaq_yousufi;
RELATE user:zainab_power  -> follows -> author:qurratulain_hyder;
RELATE user:zainab_power  -> follows -> author:abdullah_hussain;
RELATE user:zainab_power  -> follows -> author:saadat_manto;
RELATE user:zainab_power  -> follows -> author:ismat_chughtai;

RELATE user:hassan_free   -> follows -> author:ibn_e_safi;
RELATE user:hassan_free   -> follows -> author:m_a_rahat;

RELATE user:aaliya_admin  -> follows -> author:ashfaq_ahmed;
RELATE user:aaliya_admin  -> follows -> author:parveen_shakir;

RELATE user:bilal_editor  -> follows -> author:m_a_rahat;
RELATE user:bilal_editor  -> follows -> author:intizar_husain;
RELATE user:bilal_editor  -> follows -> author:bano_qudsia;

-- =====================================================================
-- Book reviews  (RELATION user -> book)
-- =====================================================================
LET $fatima_sarab_review = (RELATE user:fatima_patron -> book_review -> book:sarab SET
    rating = 5, title = 'A modern classic',
    body = 'Could not put it down. Rahat finally writes a novel that earns the suspense his fans always wanted.',
    contains_spoiler = false, reading_status = 'completed',
    verified_reader = true, helpful_count = 12, status = 'published')[0].id;

LET $zainab_sarab_review = (RELATE user:zainab_power -> book_review -> book:sarab SET
    rating = 5, title = 'Re-readable',
    body = 'Layers reveal themselves on a second pass. The flickering window chapter is a masterclass.',
    contains_spoiler = false, reading_status = 'completed',
    verified_reader = true, helpful_count = 28, status = 'published')[0].id;

LET $bilal_sarab_review = (RELATE user:bilal_editor -> book_review -> book:sarab SET
    rating = 4, title = 'Editor\'s note',
    body = 'I worked on the new edition; the prose is sharper than the 2014 release. A couple of pacing wobbles in the middle.',
    contains_spoiler = false, reading_status = 'completed',
    verified_reader = true, helpful_count = 4, status = 'published')[0].id;

LET $hassan_devta_review = (RELATE user:hassan_free -> book_review -> book:devta SET
    rating = 4, title = 'Solid',
    body = 'Enjoyed the pacing. Long but it earns its length.',
    contains_spoiler = false, reading_status = 'completed',
    helpful_count = 1, status = 'published')[0].id;

LET $zainab_devta_review = (RELATE user:zainab_power -> book_review -> book:devta SET
    rating = 5, body = 'Still in progress. Already 600 pages in and unwilling to stop.',
    contains_spoiler = false, reading_status = 'reading',
    helpful_count = 2, status = 'published')[0].id;

LET $zainab_raja_gidh_review = (RELATE user:zainab_power -> book_review -> book:raja_gidh SET
    rating = 5, title = 'On haraam',
    body = 'You don\'t read Raja Gidh once. You read it three times and pretend the first two didn\'t happen.',
    contains_spoiler = true, reading_status = 'completed',
    verified_reader = true, helpful_count = 16, status = 'published')[0].id;

LET $fatima_raja_gidh_review = (RELATE user:fatima_patron -> book_review -> book:raja_gidh SET
    rating = 5, title = 'A book that argues with itself',
    body = 'Qudsia\'s genius is that the moral framework she sets up is one she also keeps undermining.',
    contains_spoiler = false, reading_status = 'completed',
    verified_reader = true, helpful_count = 9, status = 'published')[0].id;

LET $zainab_udas_review = (RELATE user:zainab_power -> book_review -> book:udas_naslein SET
    rating = 5, title = 'The Weary Generations',
    body = 'Hussain\'s sentences are tired and so are his men, and that\'s the point.',
    contains_spoiler = false, reading_status = 'reading',
    helpful_count = 6, status = 'published')[0].id;

LET $zainab_aag_review = (RELATE user:zainab_power -> book_review -> book:aag_ka_darya SET
    rating = 4, title = 'Ambitious',
    body = '2500 years is too much weight for any novel, and yet here we are.',
    contains_spoiler = false, reading_status = 'completed',
    verified_reader = true, helpful_count = 11, status = 'published')[0].id;

LET $fatima_aag_review = (RELATE user:fatima_patron -> book_review -> book:aag_ka_darya SET
    rating = 5, title = 'Yes, all of it',
    body = 'I cannot imagine the Urdu canon without this book.',
    contains_spoiler = false, reading_status = 'completed',
    helpful_count = 7, status = 'published')[0].id;

LET $fatima_aab_review = (RELATE user:fatima_patron -> book_review -> book:aab_e_gum SET
    rating = 5, title = 'The funniest sentence-by-sentence prose in Urdu',
    body = 'Yousufi could make a footnote about a tax form funnier than most novelists\' love scenes.',
    contains_spoiler = false, reading_status = 'reading',
    helpful_count = 8, status = 'published')[0].id;

LET $bilal_basti_review = (RELATE user:bilal_editor -> book_review -> book:basti SET
    rating = 5, title = 'Memory as architecture',
    body = 'Intizar Husain\'s sentences build rooms. You walk through them long after you put the book down.',
    contains_spoiler = false, reading_status = 'completed',
    verified_reader = true, helpful_count = 14, status = 'published')[0].id;

LET $aaliya_lihaaf_review = (RELATE user:aaliya_admin -> book_review -> book:lihaaf SET
    rating = 4, title = 'Holds up',
    body = 'The title story is the famous one; the others quietly do more.',
    contains_spoiler = false, reading_status = 'completed',
    helpful_count = 5, status = 'published')[0].id;

-- A draft review (not yet published)
RELATE user:hassan_free -> book_review -> book:imran_jasoosi SET
    rating = 4, body = 'WIP — coming back to this.',
    contains_spoiler = false, reading_status = 'completed',
    helpful_count = 0, status = 'draft';

-- A flagged review (offensive content placeholder)
LET $flagged_review = (RELATE user:omar_unverified -> book_review -> book:khol_do SET
    rating = 1, title = 'Bad',
    body = 'No real critique — flagged for spam/low effort.',
    contains_spoiler = false, reading_status = 'unread',
    helpful_count = 0, status = 'flagged')[0].id;

-- =====================================================================
-- Book review votes
-- =====================================================================
RELATE user:fatima_patron -> book_review_vote -> $zainab_sarab_review     SET value = 1;
RELATE user:zainab_power  -> book_review_vote -> $fatima_sarab_review     SET value = 1;
RELATE user:hassan_free   -> book_review_vote -> $zainab_sarab_review     SET value = 1;
RELATE user:aaliya_admin  -> book_review_vote -> $zainab_sarab_review     SET value = 1;
RELATE user:bilal_editor  -> book_review_vote -> $fatima_sarab_review     SET value = 1;
RELATE user:zainab_power  -> book_review_vote -> $bilal_basti_review      SET value = 1;
RELATE user:fatima_patron -> book_review_vote -> $bilal_basti_review      SET value = 1;
RELATE user:hassan_free   -> book_review_vote -> $bilal_sarab_review      SET value = 1;
RELATE user:zainab_power  -> book_review_vote -> $fatima_aab_review       SET value = 1;
RELATE user:aaliya_admin  -> book_review_vote -> $zainab_raja_gidh_review SET value = 1;
RELATE user:fatima_patron -> book_review_vote -> $zainab_raja_gidh_review SET value = 1;
RELATE user:hassan_free   -> book_review_vote -> $zainab_devta_review     SET value = 1;
RELATE user:bilal_editor  -> book_review_vote -> $flagged_review          SET value = -1;
RELATE user:zainab_power  -> book_review_vote -> $flagged_review          SET value = -1;
RELATE user:aaliya_admin  -> book_review_vote -> $flagged_review          SET value = -1;

-- =====================================================================
-- Review flags
-- =====================================================================
CREATE review_flag:flag_omar_khol_do SET
    flagged_by = user:bilal_editor,
    review = $flagged_review,
    reason = 'spam',
    note = 'Single-word complaints with no context, repeated across multiple titles.',
    resolved = false;

CREATE review_flag:flag_fatima_resolved SET
    flagged_by = user:hassan_free,
    review = $fatima_raja_gidh_review,
    reason = 'spoiler',
    note = 'Has spoiler flag set on the review itself; flag dismissed.',
    resolved = true,
    resolved_by = user:aaliya_admin;

-- =====================================================================
-- Chapter reviews
-- =====================================================================
LET $fatima_ch1_review = (RELATE user:fatima_patron -> chapter_review -> chapter:sarab_ch1 SET
    rating = 5, body = 'The opening letter trick is older than dirt and yet it still works.',
    contains_spoiler = false, helpful_count = 4, status = 'published')[0].id;
LET $zainab_ch5_review = (RELATE user:zainab_power -> chapter_review -> chapter:sarab_ch5 SET
    rating = 5, body = 'The dream-recognition scene. I had to put the book down for a minute.',
    contains_spoiler = true, helpful_count = 7, status = 'published')[0].id;
LET $zainab_ch2_review = (RELATE user:zainab_power -> chapter_review -> chapter:sarab_ch2 SET
    rating = 4, body = 'Pacing dips a little but the 1989 callback pays off later.',
    contains_spoiler = false, helpful_count = 2, status = 'published')[0].id;
LET $bilal_basti_ch2_review = (RELATE user:bilal_editor -> chapter_review -> chapter:basti_ch2 SET
    rating = 5, body = '"Only a day\'s stay" is one of the great deadpan sentences in Urdu prose.',
    contains_spoiler = false, helpful_count = 9, status = 'published')[0].id;
LET $fatima_raja_ch2_review = (RELATE user:fatima_patron -> chapter_review -> chapter:raja_gidh_ch2 SET
    rating = 5, body = 'The vulture-king chapter is the whole book in miniature.',
    contains_spoiler = false, helpful_count = 6, status = 'published')[0].id;

-- Chapter review votes
RELATE user:fatima_patron -> chapter_review_vote -> $zainab_ch5_review     SET value = 1;
RELATE user:hassan_free   -> chapter_review_vote -> $zainab_ch5_review     SET value = 1;
RELATE user:bilal_editor  -> chapter_review_vote -> $zainab_ch5_review     SET value = 1;
RELATE user:zainab_power  -> chapter_review_vote -> $fatima_ch1_review     SET value = 1;
RELATE user:zainab_power  -> chapter_review_vote -> $bilal_basti_ch2_review SET value = 1;

-- =====================================================================
-- Highlights  (note schema: book + chapter + offset_start + offset_end + paragraph + text_snapshot)
-- =====================================================================
CREATE highlight:fatima_h1 SET
    user = user:fatima_patron, book = book:sarab, chapter = chapter:sarab_ch1,
    offset_start = 0, offset_end = 32, paragraph = 0,
    text_snapshot = 'ڈاکٹر سہیل کی صبح ایک معمولی صبح کی طرح شروع ہوئی',
    color = 'yellow', note = 'Loved the matter-of-fact opening.',
    is_public = true;
CREATE highlight:fatima_h2 SET
    user = user:fatima_patron, book = book:sarab, chapter = chapter:sarab_ch3,
    offset_start = 1820, offset_end = 1894, paragraph = 14,
    text_snapshot = 'اسے یاد آیا کہ نام پہلی بار اس فائل میں دیکھا تھا جو اب موجود نہیں',
    color = 'pink', is_public = true;
CREATE highlight:fatima_h3 SET
    user = user:fatima_patron, book = book:aab_e_gum, chapter = chapter:sarab_ch1,
    offset_start = 200, offset_end = 280, paragraph = 3,
    text_snapshot = 'بینک کا ملازم اپنے گاہک سے زیادہ اپنی پنشن سے ڈرتا ہے',
    color = 'green', note = 'Quote this somewhere.', is_public = true;

CREATE highlight:zainab_h1 SET
    user = user:zainab_power, book = book:sarab, chapter = chapter:sarab_ch1,
    offset_start = 100, offset_end = 220, paragraph = 1,
    text_snapshot = 'بارش ہلکی ہلکی برس رہی تھی اور خط میز پر پڑا تھا',
    color = 'yellow', is_public = false;
CREATE highlight:zainab_h2 SET
    user = user:zainab_power, book = book:sarab, chapter = chapter:sarab_ch2,
    offset_start = 240, offset_end = 360, paragraph = 5,
    text_snapshot = 'نام آہستہ آہستہ یاد میں واپس آرہا تھا',
    color = 'yellow', is_public = false;
CREATE highlight:zainab_h3 SET
    user = user:zainab_power, book = book:sarab, chapter = chapter:sarab_ch3,
    offset_start = 410, offset_end = 540, paragraph = 7,
    text_snapshot = 'یہ نام پہلی بار اس فائل میں نظر آیا تھا جسے کبھی کھولا نہ گیا',
    color = 'blue', note = 'Foreshadowing.', is_public = true;
CREATE highlight:zainab_h4 SET
    user = user:zainab_power, book = book:sarab, chapter = chapter:sarab_ch4,
    offset_start = 88, offset_end = 156, paragraph = 2,
    text_snapshot = 'کھڑکی میں روشنی جل بجھ رہی تھی، جیسے کوئی پیغام بھیج رہا ہو',
    color = 'purple', is_public = true;
CREATE highlight:zainab_h5 SET
    user = user:zainab_power, book = book:sarab, chapter = chapter:sarab_ch5,
    offset_start = 0, offset_end = 90, paragraph = 0,
    text_snapshot = 'ملاقات کے لیے جو وقت طے ہوا تھا، وہ گزر چکا تھا',
    color = 'pink', note = 'Best opening line of any chapter.', is_public = true;
CREATE highlight:zainab_h6 SET
    user = user:zainab_power, book = book:basti, chapter = chapter:basti_ch2,
    offset_start = 50, offset_end = 142, paragraph = 1,
    text_snapshot = 'سامان باندھتے ہوئے ماں نے کہا، صرف ایک دن کا قیام ہے',
    color = 'green', is_public = true;

CREATE highlight:bilal_h1 SET
    user = user:bilal_editor, book = book:sarab, chapter = chapter:sarab_ch6,
    offset_start = 1100, offset_end = 1240, paragraph = 12,
    text_snapshot = 'فائل کے اندر کا کاغذ پیلا پڑ چکا تھا، لیکن لکھائی ابھی تک تازہ تھی',
    color = 'blue', note = 'Editorial: re-check OCR on this paragraph.',
    is_public = false;
CREATE highlight:bilal_h2 SET
    user = user:bilal_editor, book = book:basti, chapter = chapter:basti_ch1,
    offset_start = 240, offset_end = 320, paragraph = 6,
    text_snapshot = 'نیلا کنواں اب بھی خواب میں آتا ہے',
    color = 'yellow', is_public = true;

CREATE highlight:aaliya_h1 SET
    user = user:aaliya_admin, book = book:raja_gidh, chapter = chapter:raja_gidh_ch2,
    offset_start = 0, offset_end = 110, paragraph = 0,
    text_snapshot = 'راجا گدھ کا کہنا تھا کہ حرام کا خمیر نسلوں تک سفر کرتا ہے',
    color = 'purple', is_public = true;

CREATE highlight:hassan_h1 SET
    user = user:hassan_free, book = book:sarab, chapter = chapter:sarab_ch1,
    offset_start = 50, offset_end = 130, paragraph = 0,
    text_snapshot = 'ڈاک میز پر پڑی تھی اور بارش باہر گر رہی تھی',
    color = 'yellow', is_public = false;

-- =====================================================================
-- Comments  (book + chapter required; threaded via parent)
-- =====================================================================
LET $fatima_comment_root = (CREATE comment:c_root_1 SET
    user = user:fatima_patron, book = book:sarab, chapter = chapter:sarab_ch5,
    offset_start = 0, offset_end = 90, text_snapshot = 'ملاقات کے لیے جو وقت طے ہوا تھا، وہ گزر چکا تھا',
    body = 'Does anyone else think the meeting in this chapter never actually happens? The whole scene reads like a dream-state.',
    is_spoiler = true)[0].id;
CREATE comment:c_reply_1 SET
    user = user:zainab_power, book = book:sarab, chapter = chapter:sarab_ch5,
    parent = $fatima_comment_root,
    body = 'Yes — re-read chapter 7. The fact that he can\'t distinguish his own memory from the patient\'s strongly suggests this whole meeting is fabricated.',
    is_spoiler = true;
CREATE comment:c_reply_2 SET
    user = user:bilal_editor, book = book:sarab, chapter = chapter:sarab_ch5,
    parent = $fatima_comment_root,
    body = 'Rahat confirmed this in a 2015 interview — never trust the meeting.',
    is_spoiler = true;

LET $zainab_comment_root = (CREATE comment:c_root_2 SET
    user = user:zainab_power, book = book:basti, chapter = chapter:basti_ch1,
    highlight = highlight:zainab_h6,
    body = 'The cadence here always reminds me of Premchand\'s village openings — quiet, unhurried, doomed.',
    is_spoiler = false)[0].id;
CREATE comment:c_reply_3 SET
    user = user:bilal_editor, book = book:basti, chapter = chapter:basti_ch1,
    parent = $zainab_comment_root,
    body = 'Husain explicitly cited Godan as an influence here. Good catch.',
    is_spoiler = false;

CREATE comment:c_orphan_1 SET
    user = user:hassan_free, book = book:sarab, chapter = chapter:sarab_ch1,
    body = 'Just started — gripping first chapter!',
    is_spoiler = false;

CREATE comment:c_deleted_1 SET
    user = user:omar_unverified, book = book:sarab, chapter = chapter:sarab_ch3,
    body = '[soft-deleted by moderator]',
    is_spoiler = false,
    deleted_at = time::now() - 2d;

-- Comment votes
RELATE user:zainab_power  -> comment_vote -> $fatima_comment_root SET value = 1;
RELATE user:bilal_editor  -> comment_vote -> $fatima_comment_root SET value = 1;
RELATE user:aaliya_admin  -> comment_vote -> $fatima_comment_root SET value = 1;
RELATE user:fatima_patron -> comment_vote -> $zainab_comment_root SET value = 1;
RELATE user:aaliya_admin  -> comment_vote -> $zainab_comment_root SET value = 1;
RELATE user:zainab_power  -> comment_vote -> comment:c_reply_2    SET value = 1;
RELATE user:fatima_patron -> comment_vote -> comment:c_orphan_1   SET value = 1;

-- =====================================================================
-- Word translations  (a small Urdu→English glossary, plus a couple of book-scoped notes)
-- =====================================================================
CREATE word_translation:wt_sarab SET
    word = 'سراب', translation = 'mirage',
    source_lang = 'ur', target_lang = 'en', submitted_by = user:zainab_power,
    scope = 'global', upvotes = 14, downvotes = 0;
CREATE word_translation:wt_basti SET
    word = 'بستی', translation = 'settlement / inhabited place',
    source_lang = 'ur', target_lang = 'en', submitted_by = user:bilal_editor,
    scope = 'global', upvotes = 9, downvotes = 1;
CREATE word_translation:wt_haram SET
    word = 'حرام', translation = 'forbidden; ill-gotten',
    source_lang = 'ur', target_lang = 'en', submitted_by = user:zainab_power,
    scope = 'book', book = book:raja_gidh,
    context_note = 'In Raja Gidh, the word carries an inherited, almost genetic weight.',
    upvotes = 22, downvotes = 0;
CREATE word_translation:wt_devta SET
    word = 'دیوتا', translation = 'deity, god',
    source_lang = 'ur', target_lang = 'en', submitted_by = user:fatima_patron,
    scope = 'global', upvotes = 6, downvotes = 0;
CREATE word_translation:wt_yaad SET
    word = 'یاد', translation = 'memory; remembrance',
    source_lang = 'ur', target_lang = 'en', submitted_by = user:zainab_power,
    scope = 'global', upvotes = 11, downvotes = 0;
CREATE word_translation:wt_khat SET
    word = 'خط', translation = 'letter (correspondence)',
    source_lang = 'ur', target_lang = 'en', submitted_by = user:bilal_editor,
    scope = 'chapter', book = book:sarab, chapter = chapter:sarab_ch1,
    context_note = 'Title noun of the chapter.',
    upvotes = 4, downvotes = 0;
CREATE word_translation:wt_khwab SET
    word = 'خواب', translation = 'dream',
    source_lang = 'ur', target_lang = 'en', submitted_by = user:fatima_patron,
    scope = 'global', upvotes = 8, downvotes = 0;
CREATE word_translation:wt_aag SET
    word = 'آگ', translation = 'fire',
    source_lang = 'ur', target_lang = 'en', submitted_by = user:zainab_power,
    scope = 'global', upvotes = 3, downvotes = 0;
CREATE word_translation:wt_darya SET
    word = 'دریا', translation = 'river',
    source_lang = 'ur', target_lang = 'en', submitted_by = user:zainab_power,
    scope = 'global', upvotes = 4, downvotes = 0;
CREATE word_translation:wt_udas SET
    word = 'اداس', translation = 'sad, weary, melancholic',
    source_lang = 'ur', target_lang = 'en', submitted_by = user:hassan_free,
    scope = 'global', upvotes = 5, downvotes = 0;
CREATE word_translation:wt_nasl SET
    word = 'نسل', translation = 'generation, lineage',
    source_lang = 'ur', target_lang = 'en', submitted_by = user:zainab_power,
    scope = 'global', upvotes = 4, downvotes = 0;
CREATE word_translation:wt_imarat SET
    word = 'عمارت', translation = 'building, structure',
    source_lang = 'ur', target_lang = 'en', submitted_by = user:hassan_free,
    scope = 'global', upvotes = 2, downvotes = 0;
CREATE word_translation:wt_khauf SET
    word = 'خوف', translation = 'fear, dread',
    source_lang = 'ur', target_lang = 'en', submitted_by = user:hassan_free,
    scope = 'global', upvotes = 3, downvotes = 0;
CREATE word_translation:wt_zaviya SET
    word = 'زاویہ', translation = 'angle; vantage point',
    source_lang = 'ur', target_lang = 'en', submitted_by = user:aaliya_admin,
    scope = 'book', book = book:zaavia,
    context_note = 'The title is "Zaavia" — angles of seeing.',
    upvotes = 6, downvotes = 0;

-- Translation votes
RELATE user:fatima_patron -> translation_vote -> word_translation:wt_haram  SET value = 1;
RELATE user:bilal_editor  -> translation_vote -> word_translation:wt_haram  SET value = 1;
RELATE user:aaliya_admin  -> translation_vote -> word_translation:wt_haram  SET value = 1;
RELATE user:hassan_free   -> translation_vote -> word_translation:wt_haram  SET value = 1;
RELATE user:fatima_patron -> translation_vote -> word_translation:wt_sarab  SET value = 1;
RELATE user:zainab_power  -> translation_vote -> word_translation:wt_basti  SET value = 1;
RELATE user:fatima_patron -> translation_vote -> word_translation:wt_yaad   SET value = 1;
RELATE user:bilal_editor  -> translation_vote -> word_translation:wt_khat   SET value = 1;
RELATE user:omar_unverified -> translation_vote -> word_translation:wt_basti SET value = -1;

-- =====================================================================
-- chapter_chunk  (vector search rows)
-- =====================================================================
-- The HNSW index in 0014_search is DIMENSION 1536; any insert with a
-- different array length is rejected. Real chunks come from the embedding
-- pipeline at upload time, so we just stub a handful here with
-- array::repeat-generated 1536-float vectors. Two distinct scalars so
-- HNSW doesn't see identical vectors at index build.
FOR $i IN [0, 1, 2] {
    LET $id  = type::record('chapter_chunk', 'sarab_ch1_c' + <string>$i);
    LET $emb = array::repeat(<float>(0.01 + <float>$i * 0.02), 1536);
    CREATE $id SET
        chapter = chapter:sarab_ch1, ord = $i,
        text = 'Sample chunk ' + <string>$i + ' of سراب chapter 1.',
        embedding = $emb,
        model = ai_model:embed_multilingual;
};
CREATE chapter_chunk:sarab_ch2_c0 SET chapter = chapter:sarab_ch2, ord = 0,
    text = 'رات کی خاموشی میں سہیل کو پہلی بار وہ آواز یاد آئی جو پچیس سال سے دفن تھی۔',
    embedding = array::repeat(<float>0.07, 1536),
    model = ai_model:embed_multilingual;
CREATE chapter_chunk:basti_ch1_c0 SET chapter = chapter:basti_ch1, ord = 0,
    text = 'ذاکر کو اپنا گاؤں خواب میں نظر آیا — وہی نیلا کنواں، وہی بوڑھا برگد۔',
    embedding = array::repeat(<float>0.09, 1536),
    model = ai_model:embed_multilingual;
CREATE chapter_chunk:raja_gidh_ch2_c0 SET chapter = chapter:raja_gidh_ch2, ord = 0,
    text = 'راجا گدھ کا کہنا تھا کہ حرام کا خمیر نسلوں تک سفر کرتا ہے۔',
    embedding = array::repeat(<float>0.11, 1536),
    model = ai_model:embed_multilingual;

-- =====================================================================
-- Uploaded assets  (PDFs the editor has uploaded)
-- =====================================================================
CREATE uploaded_asset:sarab_pdf SET
    user = user:bilal_editor, filename = 'Sarab+by+M.A.Rahat.pdf',
    mime = 'application/pdf', size_bytes = 4523000,
    bucket = 'local', object = 'uploads/bilal_editor/Sarab.pdf',
    status = 'ready', page_count = 320,
    sha256 = '9f2d8a1c0b7e64ce5f1d2a3b4c5d6e7f8091a2b3c4d5e6f7081929394a5b6c7d',
    finalized_at = time::now() - 7d;
CREATE uploaded_asset:devta_pdf SET
    user = user:bilal_editor, filename = 'Devta-vol-1.pdf',
    mime = 'application/pdf', size_bytes = 8200000,
    bucket = 'local', object = 'uploads/bilal_editor/Devta-vol-1.pdf',
    status = 'ready', page_count = 950,
    finalized_at = time::now() - 2h;
CREATE uploaded_asset:basti_pdf SET
    user = user:bilal_editor, filename = 'Basti+Intizar+Husain.pdf',
    mime = 'application/pdf', size_bytes = 3100000,
    bucket = 'local', object = 'uploads/bilal_editor/Basti.pdf',
    status = 'ready', page_count = 280,
    finalized_at = time::now() - 14d;
CREATE uploaded_asset:raja_gidh_pdf SET
    user = user:bilal_editor, filename = 'Raja+Gidh.pdf',
    mime = 'application/pdf', size_bytes = 5340000,
    bucket = 'local', object = 'uploads/bilal_editor/RajaGidh.pdf',
    status = 'ready', page_count = 480,
    finalized_at = time::now() - 21d;
CREATE uploaded_asset:khol_do_pdf SET
    user = user:aaliya_admin, filename = 'Khol-Do.pdf',
    mime = 'application/pdf', size_bytes = 180000,
    bucket = 'local', object = 'uploads/aaliya_admin/KholDo.pdf',
    status = 'ready', page_count = 8,
    finalized_at = time::now() - 4d;
CREATE uploaded_asset:zaavia_uploading SET
    user = user:bilal_editor, filename = 'Zaavia-vol-2.pdf',
    mime = 'application/pdf', size_bytes = 4200000,
    bucket = 'local', object = 'uploads/bilal_editor/Zaavia-vol-2.pdf',
    status = 'uploading';
CREATE uploaded_asset:corrupted_pdf SET
    user = user:bilal_editor, filename = 'broken-scan.pdf',
    mime = 'application/pdf', size_bytes = 320000,
    bucket = 'local', object = 'uploads/bilal_editor/broken-scan.pdf',
    status = 'failed', page_count = 0;

-- =====================================================================
-- Ingestion jobs  (one per pipeline stage 1..5, plus a failed and a paused)
-- =====================================================================
-- Stage 1: queued, just uploaded
CREATE ingestion_job:sarab_upload SET
    asset = uploaded_asset:sarab_pdf,
    hint_title = 'Sarab', hint_title_ur = 'سراب', hint_author = 'M. A. Rahat',
    pages = 320, size_bytes = 4523000,
    stage = 1, status = 'queued',
    ai_provider = 'claude', ai_model = 'claude-opus-4-7',
    tokens_used = 0, est_cost_usd = 0.0,
    created_by = user:bilal_editor;

CREATE ingestion_job:devta_upload SET
    asset = uploaded_asset:devta_pdf,
    hint_title = 'Devta', hint_title_ur = 'دیوتا', hint_author = 'M. A. Rahat',
    pages = 950, size_bytes = 8200000,
    stage = 1, status = 'queued',
    ai_provider = 'claude', ai_model = 'claude-sonnet-4-6',
    tokens_used = 0, est_cost_usd = 0.0,
    created_by = user:bilal_editor;

-- Stage 2: running, mid-OCR
CREATE ingestion_job:sarab_processing SET
    asset = uploaded_asset:sarab_pdf,
    hint_title = 'Sarab', hint_title_ur = 'سراب', hint_author = 'M. A. Rahat',
    pages = 320, size_bytes = 4523000,
    stage = 2, status = 'running',
    ai_provider = 'claude', ai_model = 'claude-opus-4-7',
    overall_confidence = 0.91,
    tokens_used = 124000, est_cost_usd = 1.86,
    created_by = user:bilal_editor;

-- Stage 3: paused, awaiting human review (one chapter flagged)
CREATE ingestion_job:sarab_review SET
    asset = uploaded_asset:sarab_pdf,
    hint_title = 'Sarab', hint_author = 'M. A. Rahat',
    pages = 320, size_bytes = 4523000,
    stage = 3, status = 'paused',
    ai_provider = 'claude', ai_model = 'claude-opus-4-7',
    overall_confidence = 0.89, chapters_total = 5, chapters_flagged = 1,
    tokens_used = 380000, est_cost_usd = 5.70,
    created_by = user:bilal_editor;

-- Stage 4: paused, drafts approved, cover variants generated
CREATE ingestion_job:sarab_edit SET
    asset = uploaded_asset:sarab_pdf,
    hint_title = 'Sarab', hint_author = 'M. A. Rahat',
    pages = 320, size_bytes = 4523000,
    stage = 4, status = 'paused',
    ai_provider = 'claude', ai_model = 'claude-opus-4-7',
    overall_confidence = 0.93, chapters_total = 5, chapters_flagged = 0,
    tokens_used = 410000, est_cost_usd = 6.15,
    cover_color = 'parchment', cover_glyph = 'crescent',
    created_by = user:bilal_editor;

-- Stage 5: completed, linked to book:sarab
CREATE ingestion_job:sarab_published SET
    asset = uploaded_asset:sarab_pdf, book = book:sarab,
    hint_title = 'Sarab', hint_author = 'M. A. Rahat',
    pages = 320, size_bytes = 4523000,
    stage = 5, status = 'completed',
    ai_provider = 'claude', ai_model = 'claude-opus-4-7',
    overall_confidence = 0.94, chapters_total = 8, chapters_flagged = 0,
    tokens_used = 425000, est_cost_usd = 6.38,
    cover_color = 'parchment', cover_glyph = 'crescent',
    created_by = user:bilal_editor,
    completed_at = time::now() - 29d;

-- A completed Basti job, linked
CREATE ingestion_job:basti_published SET
    asset = uploaded_asset:basti_pdf, book = book:basti,
    hint_title = 'Basti', hint_author = 'Intizar Husain',
    pages = 280, size_bytes = 3100000,
    stage = 5, status = 'completed',
    ai_provider = 'openai', ai_model = 'gpt-5',
    overall_confidence = 0.96, chapters_total = 4, chapters_flagged = 0,
    tokens_used = 312000, est_cost_usd = 4.68,
    cover_color = 'indigo', cover_glyph = 'banyan',
    created_by = user:bilal_editor,
    completed_at = time::now() - 12d;

-- A failed job (OCR couldn't recover)
CREATE ingestion_job:corrupted_failed SET
    asset = uploaded_asset:corrupted_pdf,
    hint_title = NONE, hint_author = NONE,
    pages = 0, size_bytes = 320000,
    stage = 2, status = 'failed',
    ai_provider = 'claude', ai_model = 'claude-sonnet-4-6',
    overall_confidence = 0.12,
    tokens_used = 8000, est_cost_usd = 0.12,
    created_by = user:bilal_editor;

-- A google-provider job in stage 3, paused
CREATE ingestion_job:raja_gidh_review SET
    asset = uploaded_asset:raja_gidh_pdf,
    hint_title = 'Raja Gidh', hint_author = 'Bano Qudsia',
    pages = 480, size_bytes = 5340000,
    stage = 3, status = 'paused',
    ai_provider = 'google', ai_model = 'gemini-2.5-pro',
    overall_confidence = 0.88, chapters_total = 6, chapters_flagged = 2,
    tokens_used = 295000, est_cost_usd = 1.03,
    created_by = user:bilal_editor;

-- =====================================================================
-- Pipeline steps  (per job, in order)
-- =====================================================================
CREATE pipeline_step:sproc_1 SET job = ingestion_job:sarab_processing, n = 1,
    label = 'Parsing PDF', status = 'done',
    detail = '320 pages parsed',
    started_at = time::now() - 28m, finished_at = time::now() - 27m;
CREATE pipeline_step:sproc_2 SET job = ingestion_job:sarab_processing, n = 2,
    label = 'Running OCR (Urdu)', status = 'running',
    detail = 'Processing page 142 / 320',
    started_at = time::now() - 26m;
CREATE pipeline_step:sproc_3 SET job = ingestion_job:sarab_processing, n = 3,
    label = 'Detecting chapter boundaries', status = 'pending';
CREATE pipeline_step:sproc_4 SET job = ingestion_job:sarab_processing, n = 4,
    label = 'Generating chapter summaries', status = 'pending';

CREATE pipeline_step:srev_1 SET job = ingestion_job:sarab_review, n = 1,
    label = 'Parsing PDF', status = 'done',
    detail = '320 pages parsed',
    started_at = time::now() - 3d - 4h, finished_at = time::now() - 3d - 3h - 50m;
CREATE pipeline_step:srev_2 SET job = ingestion_job:sarab_review, n = 2,
    label = 'Running OCR (Urdu)', status = 'done',
    detail = 'Average confidence 0.91',
    started_at = time::now() - 3d - 3h, finished_at = time::now() - 3d - 1h;
CREATE pipeline_step:srev_3 SET job = ingestion_job:sarab_review, n = 3,
    label = 'Detecting chapter boundaries', status = 'done',
    detail = '5 chapters detected',
    started_at = time::now() - 3d - 1h, finished_at = time::now() - 3d - 45m;
CREATE pipeline_step:srev_4 SET job = ingestion_job:sarab_review, n = 4,
    label = 'Generating chapter drafts', status = 'done',
    detail = '5 drafts written; 1 flagged for low confidence',
    started_at = time::now() - 3d - 30m, finished_at = time::now() - 3d;
CREATE pipeline_step:srev_5 SET job = ingestion_job:sarab_review, n = 5,
    label = 'Awaiting human review', status = 'running',
    detail = '1 chapter pending re-OCR',
    started_at = time::now() - 3d;

CREATE pipeline_step:sedit_1 SET job = ingestion_job:sarab_edit, n = 1,
    label = 'Parsing PDF', status = 'done',
    started_at = time::now() - 7d, finished_at = time::now() - 7d + 15m;
CREATE pipeline_step:sedit_2 SET job = ingestion_job:sarab_edit, n = 2,
    label = 'OCR + chapter detection', status = 'done',
    started_at = time::now() - 7d + 15m, finished_at = time::now() - 7d + 2h;
CREATE pipeline_step:sedit_3 SET job = ingestion_job:sarab_edit, n = 3,
    label = 'Drafts approved', status = 'done',
    detail = 'All 5 chapters approved by Bilal',
    started_at = time::now() - 6d, finished_at = time::now() - 5d;
CREATE pipeline_step:sedit_4 SET job = ingestion_job:sarab_edit, n = 4,
    label = 'Generating cover variants', status = 'done',
    detail = '2 variants generated',
    started_at = time::now() - 5d, finished_at = time::now() - 4d - 12h;
CREATE pipeline_step:sedit_5 SET job = ingestion_job:sarab_edit, n = 5,
    label = 'Awaiting publish', status = 'running',
    started_at = time::now() - 4d - 12h;

CREATE pipeline_step:corrupted_1 SET job = ingestion_job:corrupted_failed, n = 1,
    label = 'Parsing PDF', status = 'failed',
    detail = 'PDF structure invalid: xref table corrupt',
    started_at = time::now() - 6h, finished_at = time::now() - 6h + 30s;

-- =====================================================================
-- Job log entries
-- =====================================================================
CREATE job_log_entry:sproc_l1 SET job = ingestion_job:sarab_processing,
    t = time::now() - 28m, kind = 'info', message = 'Pipeline started';
CREATE job_log_entry:sproc_l2 SET job = ingestion_job:sarab_processing,
    t = time::now() - 27m, kind = 'ok',   message = 'Parsing PDF — done: 320 pages parsed';
CREATE job_log_entry:sproc_l3 SET job = ingestion_job:sarab_processing,
    t = time::now() - 26m, kind = 'info', message = 'Running OCR (Urdu) — running';
CREATE job_log_entry:sproc_l4 SET job = ingestion_job:sarab_processing,
    t = time::now() - 18m, kind = 'warn', message = 'OCR confidence on page 38: 0.71 (will retry low-confidence pages)';
CREATE job_log_entry:sproc_l5 SET job = ingestion_job:sarab_processing,
    t = time::now() - 10m, kind = 'info', message = 'OCR midway: 142 / 320 pages processed';

CREATE job_log_entry:srev_l1 SET job = ingestion_job:sarab_review,
    t = time::now() - 3d - 4h, kind = 'info', message = 'Pipeline started';
CREATE job_log_entry:srev_l2 SET job = ingestion_job:sarab_review,
    t = time::now() - 3d - 1h, kind = 'ok',   message = 'OCR complete (avg confidence 0.91)';
CREATE job_log_entry:srev_l3 SET job = ingestion_job:sarab_review,
    t = time::now() - 3d - 45m, kind = 'ok', message = 'Detected 5 chapters';
CREATE job_log_entry:srev_l4 SET job = ingestion_job:sarab_review,
    t = time::now() - 3d, kind = 'warn',
    message = 'Chapter 3 draft flagged: OCR confidence 0.62 (threshold 0.75)';
CREATE job_log_entry:srev_l5 SET job = ingestion_job:sarab_review,
    t = time::now() - 3d, kind = 'info',
    message = 'Awaiting human review';

CREATE job_log_entry:corrupted_l1 SET job = ingestion_job:corrupted_failed,
    t = time::now() - 6h, kind = 'info', message = 'Pipeline started';
CREATE job_log_entry:corrupted_l2 SET job = ingestion_job:corrupted_failed,
    t = time::now() - 6h + 30s, kind = 'err',
    message = 'Failed to parse PDF: xref table corrupt at offset 0x14c2';

-- =====================================================================
-- PDF pages  (sample rendered/OCR pages)
-- =====================================================================
FOR $n IN [1, 2, 38, 142] {
    LET $id = type::record('pdf_page', 'sproc_p' + <string>$n);
    LET $confidence = IF $n = 38 THEN 0.71 ELSE 0.94 END;
    LET $retries    = IF $n = 38 THEN 1 ELSE 0 END;
    CREATE $id SET
        job = ingestion_job:sarab_processing, n = $n,
        bucket = 'local',
        object = 'jobs/sarab_processing/pages/' + <string>$n + '.webp',
        ocr_text = 'Sample OCR text for page ' + <string>$n,
        ocr_confidence = $confidence,
        retried_count = $retries;
};

FOR $n IN [1, 2, 3] {
    LET $id = type::record('pdf_page', 'srev_p' + <string>$n);
    CREATE $id SET
        job = ingestion_job:sarab_review, n = $n,
        bucket = 'local',
        object = 'jobs/sarab_review/pages/' + <string>$n + '.webp',
        ocr_text = 'Sarab review page ' + <string>$n + ' OCR text',
        ocr_confidence = 0.92,
        retried_count = 0;
};

-- =====================================================================
-- Chapter drafts
-- =====================================================================
-- Drafts on the in-review job, one flagged, others pending approval
FOR $n IN [1, 2, 3, 4, 5] {
    LET $draft_id    = type::record('chapter_draft', 'srev_d' + <string>$n);
    LET $confidence  = IF $n = 3 THEN 0.62 ELSE 0.91 END;
    LET $status      = IF $n = 3 THEN 'flag' ELSE 'ok' END;
    LET $flag_reason = IF $n = 3 THEN 'low OCR confidence (0.62 < 0.75 threshold)' ELSE NONE END;
    LET $reocr_count = IF $n = 3 THEN 1 ELSE 0 END;
    CREATE $draft_id SET
        job = ingestion_job:sarab_review, n = $n,
        title_ur = 'باب ' + <string>$n,
        title_en = 'Chapter ' + <string>$n,
        page_range = <string>(($n - 1) * 64 + 1) + '-' + <string>($n * 64),
        ai_content = '## Chapter ' + <string>$n + '\n\nDraft body extracted from OCR + LLM clean-up.',
        ai_content_format = 'markdown',
        ai_summary = 'Summary for chapter ' + <string>$n,
        themes = ['memory', 'identity', 'time'],
        entities = ['Karachi', 'Lahore', 'Doctor Sohail'],
        confidence = $confidence,
        status = $status,
        flag_reason = $flag_reason,
        pages_re_ocr_count = $reocr_count;
};

-- Drafts on the edit job — all approved
FOR $n IN [1, 2, 3, 4, 5] {
    LET $draft_id = type::record('chapter_draft', 'sedit_d' + <string>$n);
    CREATE $draft_id SET
        job = ingestion_job:sarab_edit, n = $n,
        title_ur = 'باب ' + <string>$n,
        title_en = 'Chapter ' + <string>$n,
        page_range = <string>(($n - 1) * 64 + 1) + '-' + <string>($n * 64),
        ai_content = '## Chapter ' + <string>$n + '\n\nApproved chapter text.',
        ai_content_format = 'markdown',
        human_content = '## Chapter ' + <string>$n + '\n\nHuman-edited final.',
        ai_summary = 'Summary for chapter ' + <string>$n,
        themes = ['memory', 'identity', 'dream'],
        entities = ['Karachi', 'Doctor Sohail'],
        confidence = 0.95,
        status = 'approved',
        approved_by = user:bilal_editor,
        approved_at = time::now() - 5d,
        pages_re_ocr_count = 0;
};

-- A rejected draft on the failed job (just one, for completeness)
CREATE chapter_draft:corrupted_d1 SET
    job = ingestion_job:corrupted_failed, n = 1,
    title_ur = 'باب نامعلوم', title_en = NONE,
    page_range = '1-1',
    ai_content = '[unintelligible — OCR failed]',
    ai_content_format = 'plaintext',
    confidence = 0.12,
    status = 'rejected',
    flag_reason = 'PDF unreadable',
    pages_re_ocr_count = 3;

-- =====================================================================
-- Cover variants  (2 per finished job)
-- =====================================================================
CREATE cover_variant:sedit_v1 SET job = ingestion_job:sarab_edit,
    bucket = 'local', object = 'covers/sarab_edit/parchment.png',
    palette = {},
    prompt = 'Parchment palette with crescent glyph, evoking aged paper and lunar mystery.';
CREATE cover_variant:sedit_v2 SET job = ingestion_job:sarab_edit,
    bucket = 'local', object = 'covers/sarab_edit/midnight.png',
    palette = {},
    prompt = 'Midnight palette with star glyph, somber and contemplative.';
CREATE cover_variant:sedit_v3 SET job = ingestion_job:sarab_edit,
    bucket = 'local', object = 'covers/sarab_edit/dawn.png',
    palette = {},
    prompt = 'Dawn palette with flickering window glyph, referencing chapter 4.';

CREATE cover_variant:spub_v1 SET job = ingestion_job:sarab_published,
    bucket = 'local', object = 'covers/sarab_published/final.png',
    palette = {},
    prompt = 'Final selected cover for Sarab.';

CREATE cover_variant:basti_v1 SET job = ingestion_job:basti_published,
    bucket = 'local', object = 'covers/basti_published/indigo.png',
    palette = {},
    prompt = 'Indigo palette with banyan-tree glyph.';
CREATE cover_variant:basti_v2 SET job = ingestion_job:basti_published,
    bucket = 'local', object = 'covers/basti_published/dust.png',
    palette = {},
    prompt = 'Dust palette with old-well glyph.';

-- =====================================================================
-- Token usage  (per-user / per-job / per-model spend records)
-- =====================================================================
CREATE token_usage:tu_srev_1 SET user = user:bilal_editor,
    job = ingestion_job:sarab_review, model = ai_model:claude_opus_47,
    prompt_tokens = 220000, completion_tokens = 160000, cost_usd = 5.70,
    occurred_at = time::now() - 3d;
CREATE token_usage:tu_sedit_1 SET user = user:bilal_editor,
    job = ingestion_job:sarab_edit, model = ai_model:claude_opus_47,
    prompt_tokens = 240000, completion_tokens = 170000, cost_usd = 6.15,
    occurred_at = time::now() - 6d;
CREATE token_usage:tu_spub_1 SET user = user:bilal_editor,
    job = ingestion_job:sarab_published, model = ai_model:claude_opus_47,
    prompt_tokens = 250000, completion_tokens = 175000, cost_usd = 6.38,
    occurred_at = time::now() - 30d;
CREATE token_usage:tu_basti_1 SET user = user:bilal_editor,
    job = ingestion_job:basti_published, model = ai_model:openai_gpt5,
    prompt_tokens = 180000, completion_tokens = 132000, cost_usd = 4.68,
    occurred_at = time::now() - 13d;
CREATE token_usage:tu_corrupted_1 SET user = user:bilal_editor,
    job = ingestion_job:corrupted_failed, model = ai_model:claude_sonnet_46,
    prompt_tokens = 5000, completion_tokens = 3000, cost_usd = 0.12,
    occurred_at = time::now() - 6h;

-- Standalone (non-job) usage — e.g. ad-hoc translation queries by patrons
CREATE token_usage:tu_zainab_translate SET user = user:zainab_power,
    model = ai_model:claude_sonnet_46,
    prompt_tokens = 1200, completion_tokens = 800, cost_usd = 0.02,
    occurred_at = time::now() - 1d;
CREATE token_usage:tu_fatima_translate SET user = user:fatima_patron,
    model = ai_model:claude_sonnet_46,
    prompt_tokens = 800, completion_tokens = 500, cost_usd = 0.01,
    occurred_at = time::now() - 4h;
CREATE token_usage:tu_embed_chunks SET user = user:bilal_editor,
    model = ai_model:embed_multilingual,
    prompt_tokens = 12000, completion_tokens = 0, cost_usd = 0.0003,
    occurred_at = time::now() - 28d;
