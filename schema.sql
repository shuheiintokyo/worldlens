-- ============================================================
--  WorldLens — Supabase SQL スキーマ
--  Supabase Dashboard > SQL Editor に貼り付けて実行
-- ============================================================

-- sources テーブル（情報源・再利用可能）
create table if not exists sources (
  id          text primary key,
  name        text not null,
  url         text,
  country     text,
  lang        text default 'en'
);

-- sources 初期データ
insert into sources (id, name, url, country, lang) values
  ('economist',    'The Economist',  'https://www.economist.com',       'UK', 'en'),
  ('ft',           'Financial Times','https://www.ft.com',              'UK', 'en'),
  ('foreign-affairs','Foreign Affairs','https://www.foreignaffairs.com','US', 'en'),
  ('nikkei-asia',  'Nikkei Asia',    'https://asia.nikkei.com',         'JP', 'en'),
  ('spiegel',      'Der Spiegel',    'https://www.spiegel.de/international','DE','de'),
  ('bloomberg',    'Bloomberg',      'https://www.bloomberg.com',       'US', 'en')
on conflict (id) do nothing;

-- articles テーブル（メイン）
create table if not exists articles (
  id            text primary key,
  title_ja      text not null,
  summary_ja    text not null,
  category      text not null,
  source_id     text references sources(id) on delete set null,
  source_url    text,
  edition_date  date,
  difficulty    text default '中級',
  diff_level    integer default 2 check (diff_level between 1 and 4),
  vocab_json    text default '[]',   -- JSON配列を文字列で埋め込み
  notes_json    text default '[]',   -- JSON配列を文字列で埋め込み
  tags          text[] default '{}', -- カテゴリなどの配列
  published_at  timestamptz default now()
);

-- インデックス（ソート・フィルター用）
create index if not exists idx_articles_published on articles (published_at desc);
create index if not exists idx_articles_category  on articles (category);
create index if not exists idx_articles_edition   on articles (edition_date desc);

-- Row Level Security（読み取りは全員OK）
alter table articles enable row level security;
alter table sources  enable row level security;

create policy "articles_public_read" on articles
  for select using (true);

create policy "sources_public_read" on sources
  for select using (true);

-- ============================================================
--  初期データ投入（The Economist June 13-19 2026）
-- ============================================================
insert into articles (id, title_ja, summary_ja, category, source_id, source_url, edition_date, difficulty, diff_level, vocab_json, notes_json, tags) values

('econ-2026-06-13-saasquatch',
 'AIはSaaS産業を自滅させるか——「黙示録の4つのSaaSクワッチ」',
 'SaaSを脅かす4つの波：①AnthropicやOpenAIなどの大規模AIラボ、②HarveyやSierraなどのAIネイティブスタートアップ、③企業が自前でソフトウェアを作るDIY開発の台頭、④SaaS企業自身が自己破壊的なAI移行を余儀なくされること。Salesforce・ServiceNow・Workdayの株価は年初比平均34%安。かつて「世界を食べる」と言われたソフトウェアが、今や自分自身を食べ始めている。',
 'テクノロジー', 'economist', 'https://www.economist.com/business', '2026-06-13', '上級+', 4,
 '[{"en":"SaaSQuatch","ja":"SaaS＋Sasquatch（北米の伝説的な雪男）の造語。黙示録の四騎士も掛けた洒落たタイトル"},{"en":"incumbents","ja":"既存企業。市場のシェアをすでに持つ確立した企業。新参者（newcomer）の対義語として頻出"},{"en":"siloed nature","ja":"サイロ化した性質。穀物倉庫（silo）から転じて、組織・機能が縦割りで分断された状態"},{"en":"cannibalisation","ja":"共食い。自社の新製品が既存製品の売上を侵食すること"}]',
 '[{"term":"SaaS（Software as a Service）","ja":"ソフトウェアをインターネット経由でサブスクリプション提供するビジネスモデル。Salesforce・Workday・ServiceNowなどが代表例"},{"term":"Harvey","ja":"AIを使って弁護士業務を支援するスタートアップ。2024年末に110億ドルの評価を受けた"}]',
 ARRAY['テクノロジー','AI','ビジネス']),

('econ-2026-06-13-bibi',
 '「反抗するビビ」——ネタニヤフ首相がトランプの命令を2度無視した理由',
 'イスラエルのネタニヤフ首相がトランプ大統領の明確な停戦指示を立て続けに2度無視した。6月7日にはベイルートを空爆し、その後もガザでの軍事作戦を継続。トランプが電話口で激怒したとも伝えられる。10月の国内選挙を前にした強硬路線の維持と、アメリカのイスラエルへの影響力の限界が露呈した。',
 '中東', 'economist', 'https://www.economist.com/middle-east-and-africa', '2026-06-13', '上級', 3,
 '[{"en":"defiant","ja":"反抗的な・命令に従わない。defy（権威に逆らう）の形容詞形。見出しに頻出する政治的キーワード"},{"en":"in rapid succession","ja":"立て続けに。短い間隔で連続して起きることを示す定型句"},{"en":"mercurial","ja":"気まぐれな。水銀のように素早く変化する性質。トランプへの婉曲的な皮肉として頻出"},{"en":"tightrope","ja":"綱渡り。極めて難しいバランスを保つことを示す比喩"}]',
 '[{"term":"ネタニヤフ首相","ja":"イスラエル首相。国内では汚職裁判中でもあり、強硬路線が裁判対策にもなるとの指摘がある"},{"term":"ガザ","ja":"パレスチナ自治区。2023年10月以降イスラエルとハマスの軍事衝突が続いている"}]',
 ARRAY['中東','政治・外交','イスラエル']),

('econ-2026-06-13-china-two-halves',
 '二つの半分のゲーム——中国経済：EVの躍進と消費の沈黙',
 '中国はEV・バッテリー・再生可能エネルギーで世界をリードしながら、消費者支出は依然として冷え込んでいる。不動産危機・薄い社会保障・パンデミックの記憶が家計を縛り、4月の小売売上高は2022年末以来最低の前年比0.2%増。ゴールドマン・サックスは高技術製造業が来年には不動産の穴を埋め始めると予測するが、習近平の目標とする年率4.5〜5%成長には大きな距離がある。',
 '経済・金融', 'economist', 'https://www.economist.com/finance-and-economics', '2026-06-13', '上級', 3,
 '[{"en":"a game of two halves","ja":"サッカーの前半・後半から来た比喩。まったく異なる2つの側面を持つ状況を示す英国的表現"},{"en":"threadbare safety-net","ja":"擦り切れた安全網＝薄い社会保障。社会保障の不十分さを批判するときの典型表現"},{"en":"high-stakes gamble","ja":"高リスクの賭け。stake＝賭け金。結果が大きく二極化するリスクの高い決断を示すフレーズ"},{"en":"new productive forces","ja":"新質生産力。習近平が2023年以降多用する政治スローガンの英訳"}]',
 '[{"term":"新三様（New Three）","ja":"中国の新輸出の柱：EV・バッテリー・再生可能エネルギー設備の3品目。不動産に代わる成長エンジンとして期待される"},{"term":"鷹潭（Yingtan）","ja":"江西省の都市。古い銅産業をデジタル化・ハイテク化し、2025年に一人当たりGDPが省都を超えた事例として紹介"}]',
 ARRAY['経済・金融','中国','EV']),

('econ-2026-06-13-charlemagne',
 'ベルサイユの亡霊——ウクライナの戦争は第一次大戦より長くなった',
 '6月11日、ウクライナでの戦闘が第一次世界大戦の期間を超えた。ゼレンスキー大統領はかつてのやつれた表情から笑顔を取り戻しつつあるが、プーチンは交渉を拒否し続ける。1919年のベルサイユ条約の教訓——勝者が敗者を過度に屈辱すると次の戦争の種になる——をヨーロッパは胸に刻む必要がある。平和は両陣営が納得できない妥協に満ちたものになるだろうが、それでも来るのなら受け入れるしかない。',
 'ウクライナ', 'economist', 'https://www.economist.com/europe', '2026-06-13', '上級+', 4,
 '[{"en":"sombre milestone","ja":"重苦しい節目。sombreは暗い・陰気な。喜ばしくない記念日を示す表現"},{"en":"diktats","ja":"ドイツ語由来。一方的に押しつけられた条件・命令。ベルサイユ条約でドイツに課された苛酷な条件を指す"},{"en":"revanchism","ja":"復讐主義。敗戦や領土喪失に対して将来取り返そうとするナショナリスト的衝動"},{"en":"coalition of the willing","ja":"有志連合。条約や同盟に縛られず自発的に参加する国家グループ"}]',
 '[{"term":"ベルサイユ条約（1919年）","ja":"第一次世界大戦を終結させた平和条約。ドイツへの過大な賠償金と責任追及がヒトラー台頭・第二次大戦の一因とされる"},{"term":"Charlemagne（コラム名）","ja":"The Economistのヨーロッパ担当コラム。カール大帝（シャルルマーニュ）にちなむ"}]',
 ARRAY['ウクライナ','ヨーロッパ','外交']),

('econ-2026-06-13-worldcup-formula',
 'ワールドカップ優勝の公式——移民・身長・地理が決め手',
 'The EconomistがEloレーティングで分析した「国別サッカー強さの方程式」。富・人口・身長・地理が勝利の70%を説明する。最も強力な変数は地理と文化——南米チームはアジアに90%以上の確率で勝つ。そして最も見落とされてきた要素が移民だ。フランス代表はほぼ全員が移民の子供たち。多様なチームが勝つと移民への態度が改善するが、負けると極右支持が増えるというデータも示された。',
 '国際', 'economist', 'https://www.economist.com/international', '2026-06-13', '中級', 2,
 '[{"en":"Elo ratings","ja":"チェスから派生した強さの評価システム。対戦相手の水準を考慮してポイントが増減する"},{"en":"proxy for quality","ja":"品質の代理指標。直接測れないものを間接的に示す指標"},{"en":"bragging rights","ja":"自慢の権利。勝者として誇れる立場"},{"en":"diaspora","ja":"ディアスポラ。本国を離れて海外に定住した民族集団"}]',
 '[{"term":"ラミン・ヤマル","ja":"スペインのサッカー選手。モロッコと赤道ギニアからの移民の息子。スペイン代表の主力"},{"term":"キュラソー","ja":"カリブ海のオランダ領の島。代表選手の96%が海外生まれという極端な移民活用の例"}]',
 ARRAY['国際','スポーツ','移民','ワールドカップ']),

('econ-2026-06-13-bagehot-right',
 '右への競争——英国極右の台頭はどこまで深刻か',
 'ベルファストでスーダン人難民が男性を攻撃した事件を受け、極右政党リストアが「殺人的な第三世界の野蛮人を処刑する」と宣言。ファラージ率いるリフォームUKは「何百万人も去れ」をスローガン化した。英国の民主主義が、民衆を「救いようのない」と見下す政治家に侵食されている。スターマー首相の沈黙が事態を悪化させている。',
 '英国', 'economist', 'https://www.economist.com/britain', '2026-06-13', '上級', 3,
 '[{"en":"remorseless logic","ja":"容赦ない論理。remorselessは後悔のない・良心の呵責がない。政治的過激化の連鎖を描写"},{"en":"pulpit","ja":"演壇・説教台。教会の説教壇から転じて、指導者が公の場でメッセージを発する特権的立場"},{"en":"irredeemable","ja":"救いようのない。redemption（救済）が不可能な状態。国民への悲観的な見方を批判する文脈で使われる"},{"en":"snuffs out democracy","ja":"民主主義を消し去る。snuff out＝ろうそくを指でつまんで消す比喩"}]',
 '[{"term":"Bagehot（コラム名）","ja":"The Economistの英国政治コラム。ヴィクトリア朝の評論家ウォルター・バジョット（1826-1877）にちなむ"},{"term":"Nigel Farage","ja":"Brexit運動を率いたポピュリスト政治家。現在はReform UK（改革党）の党首として議会に返り咲き急速に影響力を拡大"}]',
 ARRAY['英国','政治','極右']),

('econ-2026-06-13-hoard-behaviour',
 '備蓄の行動学——戦略石油備蓄が底をつく',
 '第三次湾岸戦争が100日を超え、ホルムズ海峡の閉鎖で1日1500万バレルの供給不足が生じた。IEA32か国が4億バレルの協調放出を決めたが、アメリカのSPRは1980年代以来の最低水準まで低下。日本は120日分の備蓄を維持するが、高市首相は大規模な追加取り崩しに慎重。7月以降、供給危機が本格化する恐れがある。',
 'エネルギー', 'economist', 'https://www.economist.com/finance-and-economics', '2026-06-13', '上級', 3,
 '[{"en":"SPR (Strategic Petroleum Reserve)","ja":"戦略石油備蓄。1973年の石油危機後に各国が設置した政府管理の緊急備蓄"},{"en":"drawdown","ja":"取り崩し。備蓄・資産を引き出して消費すること"},{"en":"free-ride","ja":"ただ乗りする。他者の努力や費用によって利益を得ながら自分は何もしないこと。経済学の重要概念"},{"en":"hoard behaviour","ja":"溜め込み行動。hoard（溜め込む）とherd behaviour（群集行動）を組み合わせた造語タイトル"}]',
 '[{"term":"IEA（国際エネルギー機関）","ja":"1974年設立のOECD加盟国による石油消費国の協調機関。加盟国は90日分の石油輸入量相当の備蓄維持が義務"},{"term":"ホルムズ海峡","ja":"ペルシャ湾とオマーン湾を結ぶ狭い海峡。世界の石油輸送の約20%が通過する要衝"}]',
 ARRAY['エネルギー','中東','石油']),

('econ-2026-06-13-ai-wealth',
 'AI富の再分配ガイド——トランプからサンダースまで、アイデアは機能するか',
 'AIブームはジェンセン・ファン（Nvidia）やダリオ・アモーデイ（Anthropic）に巨万の富をもたらした。一方でアメリカ人の3人に2人はその恩恵が広く共有されることを疑っている。トランプはOpenAIのサム・アルトマンが提唱する「公的富裕ファンド」を支持、バーニー・サンダースは株式の50%課税を主張。ノルウェーの石油ファンドやアラスカの恒久基金が参考モデルとして挙がるが、いずれも実現すれば一人当たり年間数百ドル程度にとどまる計算だ。',
 '経済・金融', 'economist', 'https://www.economist.com/finance-and-economics', '2026-06-13', '上級', 3,
 '[{"en":"plutocrats","ja":"プルートクラット・大富豪。Pluto（冨の神）から来た語。非常に豊かで政治的影響力も持つ超富裕層"},{"en":"dilute","ja":"希薄化する。新株発行により既存株主の持分比率が下がること"},{"en":"in perpetuity","ja":"永続的に。perpetuityはラテン語起源で永久・永続。ファンドを永遠に維持するための資本保全の考え方"},{"en":"rents","ja":"経済学用語。希少な生産要素から得られる超過収益。AIの独占的な価値から生まれる超過利益"}]',
 '[{"term":"ノルウェー政府年金基金","ja":"北海石油収益を積み立てた世界最大の政府系ファンド。1.8兆ドル以上の資産。AI富裕ファンドの参考モデルとして言及"},{"term":"Sam Altman","ja":"OpenAIのCEO。ChatGPTを世に送り出した人物。AI企業が公的ファンドに株式を拠出する提案を提唱"}]',
 ARRAY['経済・金融','AI','格差'])

on conflict (id) do nothing;
