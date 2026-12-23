-- Migration: settembre_altri_ortaggi
-- Ulteriore verifica calendario semine settembre: aggiunge mese 9 dove mancante
-- su specie che lo consentono (carota, barbabietola, indivia riccia, radicchio di Chioggia)
-- e aggiunge due ortaggi da orto assenti dal catalogo (cime di rapa, scarola).

UPDATE plant_knowledge SET semina_mesi_esterno = '{3,4,7,8,9}' WHERE slug = 'carota';
UPDATE plant_knowledge SET semina_mesi_esterno = '{4,5,6,8,9}' WHERE slug = 'barbabietola-rossa';
UPDATE plant_knowledge SET semina_mesi_esterno = '{7,8,9}' WHERE slug = 'indivia-riccia';
UPDATE plant_knowledge SET semina_mesi_esterno = '{6,7,9}' WHERE slug = 'radicchio-rosso';

INSERT INTO plant_knowledge (slug, specie_nome, growth_days, attivita_suggerite, semina_mesi_esterno, semina_mesi_interno, specie_nome_scientifico, descrizione, annaffiatura, esposizione, tipo, difficolta, image_url, ph_min, ph_max, temp_germ_min, temp_ott_min, temp_ott_max, temp_toll_min, mesi_fioritura, piante_compagne, piante_incompatibili, mesi_raccolta, terriccio, portamento)
VALUES
('cime-di-rapa', 'Cime di Rapa', 60,
 '[{"nome": "Irrigazione", "offset_days": 0, "recurrence_days": 4, "color": "blue"}, {"nome": "Raccolta", "offset_days": 60, "recurrence_days": null, "color": "orange"}]'::jsonb,
 '{8,9}', '{}',
 'Brassica rapa subsp. sylvestris',
 'Brassicacea a ciclo rapido coltivata per le infiorescenze e foglie tenere, tipica dell''autunno-inverno.',
 'Regolare', 'Pieno sole',
 'ortaggio', 'Facile',
 'https://images.pexels.com/photos/17541082/pexels-photo-17541082.jpeg?auto=compress&cs=tinysrgb&h=350',
 6.0, 7.0, 5, 15, 20, -6, null,
 '{}', '{}',
 '{10,11,12}',
 'Terreno soffice e ben drenato, ricco di sostanza organica, tessitura medio-impastata (franco).',
 'eretto'),

('scarola', 'Scarola (indivia a foglia larga)', 70,
 '[{"nome": "Irrigazione", "offset_days": 0, "recurrence_days": 3, "color": "blue"}, {"nome": "Raccolta", "offset_days": 70, "recurrence_days": null, "color": "orange"}]'::jsonb,
 '{3,4,7,8,9}', '{}',
 'Cichorium endivia var. latifolia',
 'Foglia larga e liscia, cespo compatto, meno amara della riccia, resiste bene al freddo.',
 'Regolare', 'Sole/mezz''ombra',
 'ortaggio', 'Facile',
 'https://images.pexels.com/photos/7098652/pexels-photo-7098652.jpeg?auto=compress&cs=tinysrgb&h=350',
 6.0, 7.0, 8, 15, 20, -4, null,
 '{}', '{}',
 '{5,6,10,11}',
 'Terreno soffice e ben drenato, ricco di sostanza organica, tessitura medio-impastata (franco).',
 'a cespo')
ON CONFLICT (slug) DO NOTHING;
