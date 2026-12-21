-- Areia Scout · ajustes para a Google Play (21/12/2026)
-- 1) denúncias de anúncios do mural e de torneios publicados
-- 2) o que tiver 3 denúncias some para os outros
-- 3) excluir minha conta

create table if not exists public.areia_denuncias(
  id uuid primary key default gen_random_uuid(),
  tipo text not null check (tipo in ('anuncio','torneio')),
  item_id text not null,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  motivo text not null default '',
  criado timestamptz not null default now(),
  unique(tipo,item_id,user_id));
alter table public.areia_denuncias enable row level security;
drop policy if exists areia_den_ins on public.areia_denuncias;
create policy areia_den_ins on public.areia_denuncias for insert to authenticated with check (user_id=(select auth.uid()));
drop policy if exists areia_den_sel on public.areia_denuncias;
create policy areia_den_sel on public.areia_denuncias for select to authenticated using (user_id=(select auth.uid()));

create or replace function public.areia_denuncias_de(p_tipo text, p_id text) returns int
language sql stable security definer set search_path=''
as $$ select count(*)::int from public.areia_denuncias where tipo=p_tipo and item_id=p_id $$;
revoke all on function public.areia_denuncias_de(text,text) from public, anon;
grant execute on function public.areia_denuncias_de(text,text) to authenticated;

drop policy if exists anuncios_ler on public.areia_anuncios;
create policy anuncios_ler on public.areia_anuncios for select to authenticated
  using (criado_por=(select auth.uid()) or public.areia_denuncias_de('anuncio',id::text)<3);
drop policy if exists torneios_ler on public.areia_torneios;
create policy torneios_ler on public.areia_torneios for select to authenticated
  using (criado_por=(select auth.uid()) or public.areia_denuncias_de('torneio',id)<3);

create or replace function public.areia_apagar_minha_conta() returns void
language plpgsql security definer set search_path=''
as $$
declare u uuid:=auth.uid();
begin
  if u is null then raise exception 'entre na sua conta'; end if;
  -- duplas sem outro jogador: apaga a dupla inteira (jogos, membros e pedidos em cascata)
  delete from public.areia_duplas d
   where (exists(select 1 from public.areia_membros m where m.dupla_id=d.id and m.user_id=u and m.papel='jogador')
          or d.criado_por=u)
     and not exists(select 1 from public.areia_membros m where m.dupla_id=d.id and m.user_id<>u and m.papel='jogador');
  -- duplas que continuam: passa o "criado por" para o outro jogador
  update public.areia_duplas d set criado_por=(select m.user_id from public.areia_membros m where m.dupla_id=d.id and m.user_id<>u and m.papel='jogador' order by m.criado limit 1)
   where d.criado_por=u;
  update public.areia_sessoes set atualizado_por=null where atualizado_por=u;
  update public.areia_solicitacoes set decidido_por=null where decidido_por=u;
  delete from public.areia_solicitacoes where tecnico_id=u;
  delete from public.areia_membros where user_id=u;
  delete from public.areia_denuncias where user_id=u;
  delete from public.areia_anuncios where criado_por=u;
  delete from public.areia_torneios where criado_por=u;
  delete from public.areia_privado where user_id=u;
  delete from public.areia_perfis where id=u;
end $$;
revoke all on function public.areia_apagar_minha_conta() from public, anon;
grant execute on function public.areia_apagar_minha_conta() to authenticated;
