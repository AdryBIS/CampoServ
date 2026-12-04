<script lang="ts">
	import MapaPlanta from '#lib/components/MapaPlanta.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();

	let nombre = $state(data.planta.nombre);
	let cliente = $state(data.planta.cliente);
	let correo = $state(data.planta.correo_contacto);
	let direccion = $state(data.planta.direccion);
	let lat = $state(data.planta.latitud);
	let lng = $state(data.planta.longitud);
	let mensaje = $state('');
	let cargando = $state(false);
	let cargandoDireccion = $state(false);

	async function ubicar() {
		mensaje = '';
		cargando = true;
		try {
			const res = await fetch(`/api/geocode?q=${encodeURIComponent(direccion)}`);
			const j = await res.json();
			if (!j.found) {
				mensaje = 'No encontrada. Ajusta el marcador a mano.';
				return;
			}
			lat = j.lat;
			lng = j.lng;
			mensaje = j.display;
		} catch {
			mensaje = 'Error de red. Ajusta el marcador a mano.';
		} finally {
			cargando = false;
		}
	}

	async function direccionDesdePin(nuevaLat: number, nuevaLng: number) {
		cargandoDireccion = true;
		try {
			const q = new URLSearchParams({ lat: String(nuevaLat), lng: String(nuevaLng) });
			const res = await fetch(`/api/geocode?${q}`);
			const j = await res.json();
			if (j.found && j.display) {
				direccion = j.display;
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

<h1 class="mb-4 text-2xl font-bold text-[var(--brand)]">Editar planta</h1>

<form method="POST" class="card-panel grid gap-4 md:grid-cols-2">
	{#if form?.error}
		<p class="rounded-lg bg-red-50 px-3 py-2 text-sm text-red-700 md:col-span-2">{form.error}</p>
	{/if}
	<div>
		<label class="label" for="nombre">Nombre</label>
		<input class="input" id="nombre" name="nombre" required bind:value={nombre} />
	</div>
	<div>
		<label class="label" for="cliente">Cliente</label>
		<input class="input" id="cliente" name="cliente" required bind:value={cliente} />
	</div>
	<div>
		<label class="label" for="correo_contacto">Correo contacto</label>
		<input class="input" id="correo_contacto" name="correo_contacto" type="email" required bind:value={correo} />
	</div>
	<div>
		<label class="label" for="direccion">Dirección</label>
		<div class="flex gap-2">
			<input class="input" id="direccion" name="direccion" required bind:value={direccion} />
			<button class="btn-secondary shrink-0" type="button" onclick={ubicar} disabled={cargando}>Ubicar</button>
		</div>
		{#if mensaje}<p class="mt-1 text-xs text-slate-600">{mensaje}</p>{/if}
		{#if cargandoDireccion}
			<p class="mt-1 text-xs text-slate-500">Buscando dirección desde el mapa…</p>
		{/if}
	</div>
	<div>
		<label class="label" for="latitud">Latitud</label>
		<input class="input" id="latitud" name="latitud" type="number" step="any" required bind:value={lat} />
	</div>
	<div>
		<label class="label" for="longitud">Longitud</label>
		<input class="input" id="longitud" name="longitud" type="number" step="any" required bind:value={lng} />
	</div>
	<div class="md:col-span-2">
		<MapaPlanta bind:lat bind:lng editable={true} onMove={direccionDesdePin} />
	</div>
	<div class="flex gap-2 md:col-span-2">
		<button class="btn-primary" type="submit">Guardar cambios</button>
		<a class="btn-secondary" href="/plantas">Volver</a>
	</div>
</form>
