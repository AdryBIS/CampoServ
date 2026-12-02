<script lang="ts">
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();

	let plantaId = $state('');
	let fecha = $state('');
	let clima = $state<{
		disponible: boolean;
		temp_max?: number;
		temp_min?: number;
		prob_lluvia?: number | null;
		alerta_calor?: boolean;
		alerta_frio?: boolean;
	} | null>(null);
	let consultando = $state(false);

	async function consultarClima() {
		clima = null;
		const planta = data.plantas.find((p) => p.id === plantaId);
		if (!planta || !fecha) return;
		consultando = true;
		try {
			const q = new URLSearchParams({
				lat: String(planta.latitud),
				lng: String(planta.longitud),
				fecha
			});
			const res = await fetch(`/api/clima?${q}`);
			clima = await res.json();
		} catch {
			clima = { disponible: false };
		} finally {
			consultando = false;
		}
	}

	$effect(() => {
		if (plantaId && fecha) {
			consultarClima();
		}
	});
</script>

<h1 class="mb-4 text-2xl font-bold text-[var(--brand)]">Nueva orden de servicio</h1>

<form method="POST" class="card-panel grid max-w-2xl gap-4">
	{#if form?.error}
		<p class="rounded-lg bg-red-50 px-3 py-2 text-sm text-red-700">{form.error}</p>
	{/if}

	<div>
		<label class="label" for="planta_id">Planta</label>
		<select class="input" id="planta_id" name="planta_id" required bind:value={plantaId}>
			<option value="">Selecciona…</option>
			{#each data.plantas as p}
				<option value={p.id}>{p.nombre} — {p.cliente}</option>
			{/each}
		</select>
	</div>

	<div>
		<label class="label" for="tecnico_id">Técnico asignado</label>
		<select class="input" id="tecnico_id" name="tecnico_id" required>
			<option value="">Selecciona…</option>
			{#each data.tecnicos as t}
				<option value={t.id}>{t.nombre} ({t.correo})</option>
			{/each}
		</select>
		{#if data.tecnicos.length === 0}
			<p class="mt-1 text-xs text-amber-700">
				Aún no hay técnicos. Créalos en Supabase Auth y pon rol = tecnico en perfiles.
			</p>
		{/if}
	</div>

	<div>
		<label class="label" for="fecha_programada">Fecha programada</label>
		<input class="input" id="fecha_programada" name="fecha_programada" type="date" required bind:value={fecha} />
	</div>

	<div>
		<label class="label" for="descripcion">Descripción del trabajo</label>
		<textarea class="input min-h-28" id="descripcion" name="descripcion" required></textarea>
	</div>

	<div class="rounded-xl border border-slate-200 bg-slate-50 p-4 text-sm">
		<p class="font-semibold text-slate-800">Pronóstico del clima (Open-Meteo)</p>
		{#if consultando}
			<p class="mt-1 text-slate-500">Consultando…</p>
		{:else if !plantaId || !fecha}
			<p class="mt-1 text-slate-500">Elige planta y fecha para ver el clima.</p>
		{:else if clima?.disponible}
			<p class="mt-1">
				Máx {clima.temp_max} °C · Mín {clima.temp_min} °C
				{#if clima.prob_lluvia != null}
					· Lluvia {clima.prob_lluvia}%
				{/if}
			</p>
			{#if clima.alerta_calor}
				<p class="mt-2 rounded-lg bg-red-100 px-2 py-1 text-red-800">
					Alerta: temperatura máxima mayor a 38 °C
				</p>
			{/if}
			{#if clima.alerta_frio}
				<p class="mt-2 rounded-lg bg-blue-100 px-2 py-1 text-blue-800">
					Alerta: temperatura mínima menor a 0 °C
				</p>
			{/if}
		{:else}
			<p class="mt-1 text-amber-800">Pronóstico no disponible — la orden se guardará igual.</p>
		{/if}
	</div>

	<input type="hidden" name="clima_disponible" value={clima?.disponible ? 'true' : 'false'} />
	<input type="hidden" name="clima_temp_max" value={clima?.temp_max ?? ''} />
	<input type="hidden" name="clima_temp_min" value={clima?.temp_min ?? ''} />
	<input type="hidden" name="clima_prob_lluvia" value={clima?.prob_lluvia ?? ''} />

	<div class="flex gap-2">
		<button class="btn-primary" type="submit">Crear orden</button>
		<a class="btn-secondary" href="/tablero">Cancelar</a>
	</div>
</form>
