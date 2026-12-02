<script lang="ts">
	import { formatFechaHoraMX, formatFechaMX } from '#lib/date';
	import { ESTADO_COLOR } from '#lib/types';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
	let orden = $state(data.orden);
	let enviando = $state(false);
	let mensaje = $state('');
	let errorMsg = $state('');

	$effect(() => {
		orden = data.orden;
	});

	async function enviarReporte() {
		enviando = true;
		mensaje = '';
		errorMsg = '';
		try {
			const res = await fetch('/api/reporte', {
				method: 'POST',
				headers: { 'content-type': 'application/json' },
				body: JSON.stringify({ ordenId: orden.id })
			});
			const j = await res.json();
			if (!res.ok) {
				errorMsg = j.error ?? 'No se pudo enviar';
				return;
			}
			orden = { ...orden, reporte_enviado_en: j.enviado_en };
			mensaje = `Reporte enviado el ${formatFechaHoraMX(j.enviado_en)}`;
		} catch {
			errorMsg = 'Error de red. Puedes reintentar.';
		} finally {
			enviando = false;
		}
	}
</script>

<div class="mb-4 flex flex-wrap items-center justify-between gap-3">
	<div>
		<a class="text-sm text-[var(--brand-2)] hover:underline" href="/tablero">← Tablero</a>
		<h1 class="text-2xl font-bold text-[var(--brand)]">{orden.folio}</h1>
	</div>
	<span class={`badge ${ESTADO_COLOR[orden.estado]}`}>{orden.estado.replace('_', ' ')}</span>
</div>

<div class="grid gap-4 lg:grid-cols-2">
	<section class="card-panel space-y-2 text-sm">
		<h2 class="text-lg font-semibold">Datos</h2>
		<p><strong>Planta:</strong> {orden.plantas?.nombre}</p>
		<p><strong>Cliente:</strong> {orden.plantas?.cliente}</p>
		<p><strong>Técnico:</strong> {orden.perfiles?.nombre}</p>
		<p><strong>Fecha programada:</strong> {formatFechaMX(orden.fecha_programada)}</p>
		<p><strong>Descripción:</strong> {orden.descripcion}</p>
		<p><strong>Llegada:</strong> {formatFechaHoraMX(orden.hora_llegada)}</p>
		<p><strong>Cierre:</strong> {formatFechaHoraMX(orden.hora_cierre)}</p>
		<p><strong>Notas:</strong> {orden.notas ?? '—'}</p>
	</section>

	<section class="card-panel space-y-2 text-sm">
		<h2 class="text-lg font-semibold">Clima guardado</h2>
		{#if orden.clima_disponible}
			<p>Máx {orden.clima_temp_max} °C · Mín {orden.clima_temp_min} °C · Lluvia {orden.clima_prob_lluvia}%</p>
		{:else}
			<p class="text-amber-800">Pronóstico no disponible</p>
		{/if}

		{#if orden.estado === 'COMPLETADA'}
			<div class="mt-4 border-t border-slate-200 pt-4">
				<h2 class="text-lg font-semibold">Reporte al cliente</h2>
				{#if orden.reporte_enviado_en}
					<p class="text-green-700">Enviado: {formatFechaHoraMX(orden.reporte_enviado_en)}</p>
				{:else}
					<p class="text-slate-600">Aún no se ha enviado.</p>
				{/if}
				{#if mensaje}<p class="text-green-700">{mensaje}</p>{/if}
				{#if errorMsg}<p class="text-red-700">{errorMsg}</p>{/if}
				<button class="btn-accent mt-2" type="button" onclick={enviarReporte} disabled={enviando}>
					{enviando ? 'Enviando…' : 'Enviar reporte al cliente'}
				</button>
			</div>
		{/if}
	</section>

	<section class="card-panel lg:col-span-2">
		<h2 class="mb-3 text-lg font-semibold">Evidencias</h2>
		<div class="grid gap-3 sm:grid-cols-2">
			{#each orden.evidencias as e}
				<figure class="overflow-hidden rounded-xl border border-slate-200">
					<img class="h-48 w-full object-cover" src={e.url} alt={`Foto ${e.etiqueta}`} />
					<figcaption class="px-3 py-2 text-sm font-medium">{e.etiqueta}</figcaption>
				</figure>
			{:else}
				<p class="text-sm text-slate-500">Sin fotos todavía.</p>
			{/each}
		</div>
	</section>
</div>
