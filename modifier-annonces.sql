-- Dauphin Ivoire : autoriser chaque client à modifier SES annonces
drop policy if exists "modifier sa propre annonce" on public.annonces;
create policy "modifier sa propre annonce" on public.annonces
  for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Une annonce modifiée par un client repasse en validation ;
-- il ne peut ni l'approuver lui-même ni la mettre à la une gratuitement.
create or replace function public.proteger_annonce() returns trigger
language plpgsql as $$
begin
  if current_user = 'authenticated' and not public.est_admin() then
    new.user_id := old.user_id;
    new.top := old.top;
    new.statut := old.statut;
    if (new.titre, new.cat, new.ville, new.prix, new.description, new.tel, new.photo)
       is distinct from (old.titre, old.cat, old.ville, old.prix, old.description, old.tel, old.photo) then
      new.statut := 'attente';
    end if;
  end if;
  return new;
end $$;

drop trigger if exists proteger_annonce on public.annonces;
create trigger proteger_annonce before update on public.annonces
  for each row execute function public.proteger_annonce();
