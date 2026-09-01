-- Migration: plant_seeding_rampicanti_fioriti
-- Aggiunge la bouganville, assente dal catalogo, insieme ad altri 10 rampicanti/arbusti
-- fioriti simili (piante da pergola, balcone e giardino), sullo stesso modello delle
-- migration plant_seeding_appartamento* e plant_seeding_alberi* esistenti.

INSERT INTO plant_knowledge (slug, specie_nome, growth_days, semina_mesi_esterno, semina_mesi_interno, specie_nome_scientifico, descrizione, annaffiatura, esposizione, tipo, difficolta, mesi_raccolta, piante_compagne, piante_incompatibili, attivita_suggerite)
VALUES

('bouganville', 'Bouganville', 1825, '{4,5,6}', '{}', 'Bougainvillea glabra',
 'Rampicante spinoso e vigoroso originario del Sud America, produce vistose bratee colorate (non veri fiori) da primavera ad autunno. Ama il caldo e teme il gelo sotto i 5°C.',
 'ogni 7-10 giorni in estate, ridurre drasticamente in inverno', 'Pieno sole',
 'arbusto', 'Facile', '{5,6,7,8,9,10}',
 '{}', '{}',
 '[{"nome": "Irrigazione", "offset_days": 0, "recurrence_days": 8, "color": "blue"}, {"nome": "Concimazione", "offset_days": 30, "recurrence_days": 30, "color": "green"}, {"nome": "Potatura", "offset_days": 365, "recurrence_days": 365, "color": "purple"}]'::jsonb),

('plumbago', 'Plumbago', 1095, '{4,5,9}', '{}', 'Plumbago auriculata',
 'Arbusto rampicante a crescita rapida con fiori azzurro cielo riuniti a grappolo, fiorisce quasi ininterrottamente dalla primavera all''autunno.',
 'ogni 5-6 giorni in estate, ridurre in inverno', 'Pieno sole o mezza ombra',
 'arbusto', 'Facile', '{5,6,7,8,9,10}',
 '{}', '{}',
 '[{"nome": "Irrigazione", "offset_days": 0, "recurrence_days": 5, "color": "blue"}, {"nome": "Potatura", "offset_days": 365, "recurrence_days": 365, "color": "purple"}]'::jsonb),

('passiflora', 'Passiflora (fiore della passione)', 730, '{3,4,9,10}', '{}', 'Passiflora caerulea',
 'Rampicante vigorosissimo aggrappante tramite viticci, dai fiori dalla struttura complessa e simbolica; nei climi più caldi produce anche piccoli frutti eduli in autunno.',
 'ogni 4-5 giorni, terreno sempre leggermente umido', 'Pieno sole o mezza ombra',
 'arbusto', 'Facile', '{6,7,8,9}',
 '{}', '{}',
 '[{"nome": "Irrigazione", "offset_days": 0, "recurrence_days": 4, "color": "blue"}, {"nome": "Potatura", "offset_days": 180, "recurrence_days": 365, "color": "purple"}]'::jsonb),

('glicine', 'Glicine', 1825, '{10,11,2,3}', '{}', 'Wisteria sinensis',
 'Rampicante legnoso a foglia caduca molto vigoroso, produce lunghi grappoli di fiori violacei profumati in primavera, prima o insieme alla comparsa delle foglie.',
 'ogni 8-10 giorni nel primo anno, poi occasionale una volta ben radicato', 'Pieno sole',
 'arbusto', 'Medio', '{4,5}',
 '{}', '{}',
 '[{"nome": "Irrigazione", "offset_days": 0, "recurrence_days": 9, "color": "blue"}, {"nome": "Potatura", "offset_days": 180, "recurrence_days": 180, "color": "purple"}]'::jsonb),

('gelsomino', 'Gelsomino comune', 1095, '{3,4,9,10}', '{}', 'Jasminum officinale',
 'Rampicante sarmentoso a foglia semi-persistente, fiori bianchi stellati molto profumati che si aprono soprattutto nei mesi estivi.',
 'ogni 6-7 giorni, terreno leggermente umido', 'Pieno sole o mezza ombra',
 'arbusto', 'Facile', '{6,7,8,9}',
 '{}', '{}',
 '[{"nome": "Irrigazione", "offset_days": 0, "recurrence_days": 6, "color": "blue"}]'::jsonb),

('mandevilla', 'Mandevilla (Dipladenia)', 730, '{5,6}', '{}', 'Mandevilla sanderi',
 'Rampicante tropicale sempreverde con fiori a tromba dai colori vivaci, molto diffuso su balconi e terrazzi; teme il freddo sotto i 10°C.',
 'ogni 4-5 giorni in estate, ridurre in inverno', 'Pieno sole o luce intensa',
 'arbusto', 'Medio', '{5,6,7,8,9,10}',
 '{}', '{}',
 '[{"nome": "Irrigazione", "offset_days": 0, "recurrence_days": 4, "color": "blue"}, {"nome": "Concimazione", "offset_days": 30, "recurrence_days": 30, "color": "green"}]'::jsonb),

('lantana', 'Lantana', 730, '{4,5,6}', '{}', 'Lantana camara',
 'Arbusto cespuglioso a fioritura continua da primavera ad autunno, con infiorescenze multicolori che cambiano tonalità nel tempo; molto resistente e attira farfalle.',
 'ogni 6-7 giorni, tollera brevi periodi di siccità', 'Pieno sole',
 'arbusto', 'Facile', '{5,6,7,8,9,10}',
 '{}', '{}',
 '[{"nome": "Irrigazione", "offset_days": 0, "recurrence_days": 6, "color": "blue"}, {"nome": "Potatura", "offset_days": 365, "recurrence_days": 365, "color": "purple"}]'::jsonb),

('oleandro', 'Oleandro', 1825, '{3,4,9,10}', '{}', 'Nerium oleander',
 'Arbusto sempreverde mediterraneo molto resistente a siccità, vento e salsedine, produce vistosi fiori estivi. Attenzione: tutte le parti della pianta sono tossiche.',
 'ogni 8-10 giorni in estate, minima in inverno', 'Pieno sole',
 'arbusto', 'Facile', '{6,7,8,9}',
 '{}', '{}',
 '[{"nome": "Irrigazione", "offset_days": 0, "recurrence_days": 9, "color": "blue"}, {"nome": "Potatura", "offset_days": 365, "recurrence_days": 365, "color": "purple"}]'::jsonb),

('rincospermo', 'Rincospermo (gelsomino stellato)', 1095, '{3,4,9,10}', '{}', 'Trachelospermum jasminoides',
 'Rampicante sempreverde a crescita moderata, foglie lucide e fiori bianchi a stella molto profumati in tarda primavera; ottimo per coprire pergole e recinzioni.',
 'ogni 7-8 giorni, terreno leggermente umido', 'Pieno sole o mezza ombra',
 'arbusto', 'Facile', '{5,6,7}',
 '{}', '{}',
 '[{"nome": "Irrigazione", "offset_days": 0, "recurrence_days": 7, "color": "blue"}]'::jsonb),

('clerodendrum', 'Clerodendrum (cuore di Gesù)', 1095, '{5,6}', '{}', 'Clerodendrum thomsoniae',
 'Rampicante tropicale sempreverde con vistose infiorescenze bicolori bianco e rosso a forma di cuore, fiorisce da primavera a estate; teme il freddo.',
 'ogni 5-6 giorni, terreno sempre leggermente umido', 'Luce intensa, sole filtrato',
 'arbusto', 'Medio', '{4,5,6,7}',
 '{}', '{}',
 '[{"nome": "Irrigazione", "offset_days": 0, "recurrence_days": 5, "color": "blue"}]'::jsonb),

('campsis', 'Campsis (bignonia rampicante)', 1825, '{10,11,3,4}', '{}', 'Campsis radicans',
 'Rampicante legnoso vigoroso e autoaggrappante a foglia caduca, produce numerosi fiori a tromba arancio-rossi in estate; molto rustico e resistente.',
 'ogni 8-10 giorni nel primo anno, poi occasionale', 'Pieno sole',
 'arbusto', 'Facile', '{7,8,9}',
 '{}', '{}',
 '[{"nome": "Irrigazione", "offset_days": 0, "recurrence_days": 9, "color": "blue"}, {"nome": "Potatura", "offset_days": 365, "recurrence_days": 365, "color": "purple"}]'::jsonb)

ON CONFLICT (slug) DO NOTHING;
