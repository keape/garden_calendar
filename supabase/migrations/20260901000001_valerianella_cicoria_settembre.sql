-- Migration: valerianella_cicoria_settembre
-- Aggiunge Valerianella (songino), assente dal catalogo, seminabile in pieno campo
-- da luglio a settembre. Corregge cicoria-catalogna aggiungendo settembre alla semina esterna.

INSERT INTO plant_knowledge (slug, specie_nome, growth_days, attivita_suggerite, semina_mesi_esterno, semina_mesi_interno, specie_nome_scientifico, descrizione, annaffiatura, esposizione, tipo, difficolta, image_url, ph_min, ph_max, temp_germ_min, temp_ott_min, temp_ott_max, temp_toll_min, mesi_fioritura, piante_compagne, piante_incompatibili, mesi_raccolta, terriccio, portamento)
VALUES
('valerianella', 'Valerianella (songino)', 45,
 '[{"nome": "Irrigazione", "offset_days": 0, "recurrence_days": 3, "color": "blue"}, {"nome": "Raccolta", "offset_days": 45, "recurrence_days": null, "color": "orange"}]'::jsonb,
 '{3,4,7,8,9}', '{}',
 'Valerianella locusta',
 'Insalata invernale a crescita compatta, foglie tenere dal sapore delicato, resiste bene al freddo.',
 'Regolare, terreno sempre leggermente umido', 'Sole/mezz''ombra',
 'ortaggio', 'Facile',
 'https://images.pexels.com/photos/6632155/pexels-photo-6632155.jpeg?auto=compress&cs=tinysrgb&h=350',
 6.5, 7.5, 8, 10, 15, -5, null,
 '{}', '{}',
 '{9,10,11,12,1}',
 'Terreno soffice e ben drenato, ricco di sostanza organica, tessitura medio-impastata (franco).',
 'a rosetta')
ON CONFLICT (slug) DO NOTHING;

UPDATE plant_knowledge
SET semina_mesi_esterno = '{3,4,8,9}'
WHERE slug = 'cicoria-catalogna';
