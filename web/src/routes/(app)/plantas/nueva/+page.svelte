<script lang="ts">
	import MapaPlanta from '#lib/components/MapaPlanta.svelte';
	import type { PageProps } from './$types';

	let { form }: PageProps = $props();

	let nombre = $state(String(form?.values?.nombre ?? ''));
	let cliente = $state(String(form?.values?.cliente ?? ''));
	let correo = $state(String(form?.values?.correo_contacto ?? ''));
	let direccion = $state(String(form?.values?.direccion ?? ''));
	let lat = $state(Number(form?.values?.latitud ?? 28.6353));
	let lng = $state(Number(form?.values?.longitud ?? -106.0889));
	let ubicado = $state(true);
	let mensaje = $state('Puedes hacer clic en el mapa para marcar el punto, o usar Ubicar.');
	let cargando = $state(false);
	let cargandoDireccion = $state(false);

	async function ubicar() {
		mensaje = '';
		if (!direccion.trim()) {
			mensaje = 'Escribe la dirección primero.';
			return;
		}
		cargando = true;
		try {
			const res = await fetch(`/api/geocode?q=${encodeURIComponent(direccion)}`);
			const data = await res.json();
			if (!data.found) {
				mensaje =
					'No se encontró la dirección. Captura latitud y longitud a mano o mueve el marcador.';
				ubicado = true;
				return;
			}
			lat = data.lat;
			lng = data.lng;
			ubicado = true;
			mensaje = `Ubicada: ${data.display}`;
		} catch {
			mensaje = 'Error de red al geocodificar. Puedes marcar el punto a mano.';
			ubicado = true;
		} finally {
			cargando = false;
		}
	}

	async function direccionDesdePin(nuevaLat: number, nuevaLng: number) {
		cargandoDireccion = true;
		try {
			const q = new URLSearchParams({ lat: String(nuevaLat), lng: String(nuevaLng) });
			const res = await fetch(`/api/geocode?${q}`);
			const data = await res.json();
			if (data.found && data.display) {
				direccion = data.display;
				mensaje = 'Dirección actualizada desde el mapa.';
			} else {
				mensaje = 'No se pudo obtener la dirección exacta desde el mapa.';
			}
		} catch {
			mensaje = 'No se pudo obtener la dirección desde el mapa.';
		} finally {
			cargandoDireccion = false;
		}
	}
</script>

<h1 class="mb-4 text-2xl font-bold text-[var(--brand)]">Nueva planta</h1>

<form method="POST" class="card-panel grid gap-4 md:grid-cols-2">
	{#if form?.error}
		<p class="rounded-lg bg-red-50 px-3 py-2 text-sm text-red-700 md:col-span-2">{form.error}</p>
	{/if}

	<div>
		<label class="label" for="nombre">Nombre de la planta</label>
		<input class="input" id="nombre" name="nombre" required bind:value={nombre} />
	</div>
	<div>
		<label class="label" for="cliente">Cliente</label>
		<input class="input" id="cliente" name="cliente" required bind:value={cliente} />
	</div>
	<div>
		<label class="label" for="correo_contacto">Correo del contacto</label>
		<input
			class="input"
			id="correo_contacto"
			name="correo_contacto"
			type="email"
			required
			bind:value={correo}
		/>
	</div>
	<div>
		<label class="label" for="direccion">Dirección</label>
		<div class="flex gap-2">
			<input class="input" id="direccion" name="direccion" required bind:value={direccion} />
			<button class="btn-secondary shrink-0" type="button" onclick={ubicar} disabled={cargando}>
				{cargando ? '…' : 'Ubicar'}
			</button>
		</div>
		{#if mensaje}
			<p class="mt-1 text-xs text-slate-600">{mensaje}</p>
		{/if}
		{#if cargandoDireccion}
			<p class="mt-1 text-xs text-slate-500">Buscando dirección desde el mapa…</p>
		{/if}
	</div>

	<div>
		<label class="label" for="latitud">Latitud</label>
		<input
			class="input"
			id="latitud"
			name="latitud"
			type="number"
			step="any"
			required
			bind:value={lat}
			oninput={() => (ubicado = true)}
		/>
	</div>
	<div>
		<label class="label" for="longitud">Longitud</label>
		<input
			class="input"
			id="longitud"
			name="longitud"
			type="number"
			step="any"
			required
			bind:value={lng}
			oninput={() => (ubicado = true)}
		/>
	</div>

	{#if ubicado}
		<div class="md:col-span-2">
			<MapaPlanta bind:lat bind:lng editable={true} onMove={direccionDesdePin} />
		</div>
	{/if}

	<div class="flex gap-2 md:col-span-2">
		<button class="btn-primary" type="submit">Guardar planta</button>
		<a class="btn-secondary" href="/plantas">Cancelar</a>
	</div>
</form>
