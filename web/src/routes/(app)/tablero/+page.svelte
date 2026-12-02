<script lang="ts">
	import { onMount } from 'svelte';
	import { createSupabaseBrowserClient } from '#lib/supabase/client';
	import { formatFechaMX } from '#lib/date';
	import { ESTADO_COLOR, type Orden } from '#lib/types';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
	let ordenes = $state<Orden[]>(data.ordenes as Orden[]);

	$effect(() => {
		ordenes = data.ordenes as Orden[];
	});

	onMount(() => {
		const supabase = createSupabaseBrowserClient();
		const channel = supabase
			.channel('tablero-ordenes')
			.on(
				'postgres_changes',
				{ event: '*', schema: 'public', table: 'ordenes' },
				async () => {
					const { data: fresh } = await supabase
						.from('ordenes')
						.select(
							`
							*,
							plantas ( id, nombre, cliente ),
							perfiles:tecnico_id ( id, nombre, correo )
						`
						)
						.order('created_at', { ascending: false });
					if (fresh) ordenes = fresh as Orden[];
				}
			)
			.subscribe();

		return () => {
			supabase.removeChannel(channel);
		};
	});
</script>

<div class="mb-6 flex flex-wrap items-end justify-between gap-3">
	<div>
		<h1 class="text-2xl font-bold text-[var(--brand)]">Tablero de órdenes</h1>
		<p class="text-sm text-slate-600">Se actualiza solo cuando el técnico cambia el estado (tiempo real).</p>
	</div>
	<a class="btn-primary" href="/ordenes/nueva">+ Nueva orden</a>
</div>

<div class="card-panel overflow-x-auto">
	<table class="w-full min-w-[720px] text-left text-sm">
		<thead>
			<tr class="border-b border-slate-200 text-slate-500">
				<th class="px-2 py-2 font-medium">Folio</th>
				<th class="px-2 py-2 font-medium">Planta</th>
				<th class="px-2 py-2 font-medium">Técnico</th>
				<th class="px-2 py-2 font-medium">Fecha</th>
				<th class="px-2 py-2 font-medium">Estado</th>
			</tr>
		</thead>
		<tbody>
			{#each ordenes as o (o.id)}
				<tr class="border-b border-slate-100 hover:bg-slate-50/80">
					<td class="px-2 py-3">
						<a class="font-semibold text-[var(--brand-2)] hover:underline" href={`/ordenes/${o.id}`}
							>{o.folio}</a
						>
					</td>
					<td class="px-2 py-3">{o.plantas?.nombre ?? '—'}</td>
					<td class="px-2 py-3">{o.perfiles?.nombre ?? '—'}</td>
					<td class="px-2 py-3">{formatFechaMX(o.fecha_programada)}</td>
					<td class="px-2 py-3">
						<span class={`badge ${ESTADO_COLOR[o.estado]}`}>{o.estado.replace('_', ' ')}</span>
					</td>
				</tr>
			{:else}
				<tr>
					<td class="px-2 py-8 text-center text-slate-500" colspan="5">
						Aún no hay órdenes. Crea la primera.
					</td>
				</tr>
			{/each}
		</tbody>
	</table>
</div>
