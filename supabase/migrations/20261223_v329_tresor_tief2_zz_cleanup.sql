-- Tresor, deeper files: clean-up after the review of 22.12.2026.
-- Exhibits that were doubles, unsafe or not free to show are removed again, and full texts
-- that are not public domain are emptied, but only where the text is still the one these files wrote.
-- Runs again on every push and changes nothing the second time.
DELETE FROM public.tresor_exhibits WHERE id IN (
  'nimitz-60',
  'schwarz-amlash-64',
  'schwarz-amlash-66',
  'schwarz-falschgeld-64',
  'schwarz-flora-64',
  'schwarz-flora-65',
  'schwarz-hunt-buch-62',
  'schwarz-hunt-buch-63',
  'schwarz-hunt-buch-64',
  'schwarz-kostikow-63',
  'schwarz-kostikow-64',
  'schwarz-maheu-60',
  'schwarz-maheu-61',
  'schwarz-maheu-62',
  'schwarz-mexiko-62',
  'schwarz-mexiko-63',
  'schwarz-nosenko-63',
  'schwarz-nosenko-64',
  'schwarz-nosenko-65',
  'schwarz-peking-65',
  'schwarz-tarnfirmen-62',
  'schwarz-tarnfirmen-64',
  'stasi-zersetzung-52',
  'swerdlowsk-52',
  'theranos-64',
  'ton-alexander-62',
  'ton-apollo1-53',
  'ton-chruschtschow-65',
  'ton-krebs-58',
  'ton-lsd-42',
  'ton-oswald-41',
  'ton-oswald-42',
  'ton-oswald-43',
  'ton-oswald-48',
  'ton-u2-64',
  'ton-v2-62',
  'trotzki-65',
  'trotzki-66',
  'trotzki-67',
  'wilson-archiv-63',
  'wilson-archiv-64'
);
UPDATE public.tresor_entries SET full_text = '' WHERE id = 'nsu-akten-hessen' AND md5(left(full_text, 300)) = 'f15d7e356ffd2ae26cb6f9e4913d7f87';
UPDATE public.tresor_entries SET full_text = '' WHERE id = 'orlandi' AND md5(left(full_text, 300)) = '2159e3836e4170c5243fe794649736f7';
UPDATE public.tresor_entries SET full_text = '' WHERE id = 'papstattentat' AND md5(left(full_text, 300)) = '421990b651d878e852ba4bff80a8f1fe';
UPDATE public.tresor_entries SET full_text = '' WHERE id = 'pius' AND md5(left(full_text, 300)) = '005df2fa470e4dc566ac73cb2636fb0f';
UPDATE public.tresor_entries SET full_text = '' WHERE id = 'ton-trotzki' AND md5(left(full_text, 300)) = '7befb0f61d89b3d947e7a2889391c1d4';
UPDATE public.tresor_entries SET full_text = '' WHERE id = 'vinland' AND md5(left(full_text, 300)) = '4111e27d3cb47d994faed298ce2e9080';
UPDATE public.tresor_entries SET full_text = '' WHERE id = 'wilson-archiv' AND md5(left(full_text, 300)) = 'c12317ebbd5725f75495fa247a9db11a';
