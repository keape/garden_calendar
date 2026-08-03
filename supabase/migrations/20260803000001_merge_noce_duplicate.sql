-- Il catalogo contiene due voci per lo stesso albero (Juglans regia): 'noce' e 'noce_comune'.
-- Ripunta eventuali riferimenti da 'noce_comune' a 'noce', unisce le informazioni migliori
-- delle due righe nella voce superstite 'noce', poi elimina il duplicato.

do $$
declare
  v_noce_id uuid;
  v_noce_comune_id uuid;
begin
  select id into v_noce_id from plant_knowledge where slug = 'noce';
  select id into v_noce_comune_id from plant_knowledge where slug = 'noce_comune';

  if v_noce_id is null or v_noce_comune_id is null then
    return;
  end if;

  update piante_coltivate set specie_id = v_noce_id where specie_id = v_noce_comune_id;
  update wishlist_items set plant_knowledge_id = v_noce_id where plant_knowledge_id = v_noce_comune_id;

  update plant_knowledge
  set
    descrizione = 'Albero maestoso a crescita lenta, radice allelopatica: mantenere distanza da altre colture.',
    annaffiatura = 'ogni 5-8 giorni nel primo anno, poi regolare nei periodi siccitosi',
    terriccio = 'Terreno di medio impasto, profondo, fresco e ben drenato, ricco di sostanza organica.',
    difficolta = 'Medio',
    semina_mesi_esterno = array[10,11,2,3,4]
  where slug = 'noce';

  delete from plant_knowledge where id = v_noce_comune_id;
end $$;
