-- Migration: crisantemo_settembre
-- Verifica calendario semine settembre estesa a fiori e frutti.
-- Frutti (alberi da frutto, piccoli frutti a radice nuda, bulbi tulipano/giglio):
-- confermato via ricerca che settembre è generalmente prematuro, ottobre resta
-- il mese corretto per la messa a dimora -> nessuna modifica necessaria.
-- Fiori esistenti con mese 9 mancante/presente verificati, tutti corretti.
-- Unica lacuna reale: il crisantemo, fiore autunnale per eccellenza (settembre),
-- assente dal catalogo.

INSERT INTO plant_knowledge (slug, specie_nome, growth_days, attivita_suggerite, semina_mesi_esterno, semina_mesi_interno, specie_nome_scientifico, descrizione, annaffiatura, esposizione, tipo, difficolta, image_url, ph_min, ph_max, temp_germ_min, temp_ott_min, temp_ott_max, temp_toll_min, mesi_fioritura, piante_compagne, piante_incompatibili, mesi_raccolta, terriccio, portamento)
VALUES
('crisantemo', 'Crisantemo', 90,
 '[{"nome": "Irrigazione", "color": "blue", "offset_days": 0, "recurrence_days": 4}, {"nome": "Sfioritura", "color": "purple", "offset_days": 40, "recurrence_days": 14}, {"nome": "Concimazione", "color": "red", "offset_days": 0, "recurrence_days": 20}]'::jsonb,
 '{3,4,9}', '{}',
 'Chrysanthemum morifolium',
 'Perenne autunnale per eccellenza, messa a dimora a settembre per fioritura ottobre-novembre, tollera bene il freddo.',
 'Regolare', 'Pieno sole',
 'fiore', 'Facile',
 'https://images.pexels.com/photos/34668695/pexels-photo-34668695.jpeg?auto=compress&cs=tinysrgb&h=350',
 6.0, 6.5, 15, 15, 22, -10, '{9,10,11}',
 null, null,
 null,
 'Terreno fertile, ben drenato, ricco di sostanza organica.',
 'cespuglioso')
ON CONFLICT (slug) DO NOTHING;
