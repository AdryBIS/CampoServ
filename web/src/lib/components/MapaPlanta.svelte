<script lang="ts">
	import { onDestroy, onMount } from 'svelte';
	import type { Map as LeafletMap, Circle, Marker } from 'leaflet';

	interface Props {
		lat: number;
		lng: number;
		radio?: number;
		height?: string;
		editable?: boolean;
		onMove?: (lat: number, lng: number) => void;
	}

	let {
		lat = $bindable(),
		lng = $bindable(),
		radio = 150,
		height = '280px',
		editable = false,
		onMove
	}: Props = $props();

	let mapEl: HTMLDivElement | undefined = $state();
	let map: LeafletMap | undefined;
	let marker: Marker | undefined;
	let circle: Circle | undefined;
	let dragging = false;
	let Lref: typeof import('leaflet') | undefined;

	function aplicarPosicion(nuevaLat: number, nuevaLng: number, fromUser = false) {
		lat = nuevaLat;
		lng = nuevaLng;
		marker?.setLatLng([nuevaLat, nuevaLng]);
		circle?.setLatLng([nuevaLat, nuevaLng]);
		if (fromUser) onMove?.(nuevaLat, nuevaLng);
	}

	onMount(async () => {
		const L = await import('leaflet');
		Lref = L;
		if (!mapEl) return;

		// eslint-disable-next-line @typescript-eslint/no-explicit-any
		delete (L.Icon.Default.prototype as any)._getIconUrl;
		L.Icon.Default.mergeOptions({
			iconRetinaUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon-2x.png',
			iconUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon.png',
			shadowUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-shadow.png'
		});

		map = L.map(mapEl, { tap: true }).setView([lat, lng], 16);
		L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
			attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>',
			maxZoom: 19
		}).addTo(map);

		// A veces el mapa no recibe clics hasta recalcular tamaño
		setTimeout(() => map?.invalidateSize(), 100);

		marker = L.marker([lat, lng], {
			draggable: editable,
			autoPan: true
		}).addTo(map);

		circle = L.circle([lat, lng], {
			radius: radio,
			color: '#1a6b8a',
			fillColor: '#1a6b8a',
			fillOpacity: 0.15
		}).addTo(map);

		if (editable) {
			marker.on('dragstart', () => {
				dragging = true;
			});
			marker.on('drag', () => {
				const p = marker!.getLatLng();
				circle?.setLatLng(p);
			});
			marker.on('dragend', () => {
				const p = marker!.getLatLng();
				aplicarPosicion(p.lat, p.lng, true);
				dragging = false;
			});

			// Clic en el mapa = mover el pin (más fácil que arrastrar)
			map.on('click', (e) => {
				aplicarPosicion(e.latlng.lat, e.latlng.lng, true);
			});
		}
	});

	$effect(() => {
		const la = lat;
		const ln = lng;
		const r = radio;
		if (!marker || !circle || !map || dragging) return;

		const actual = marker.getLatLng();
		if (Math.abs(actual.lat - la) > 1e-7 || Math.abs(actual.lng - ln) > 1e-7) {
			marker.setLatLng([la, ln]);
			circle.setLatLng([la, ln]);
			map.setView([la, ln]);
		}
		circle.setRadius(r);
	});

	onDestroy(() => {
		map?.remove();
	});
</script>

<div
	class="overflow-hidden rounded-xl border border-slate-200"
	style={`height:${height}`}
	bind:this={mapEl}
></div>
{#if editable}
	<p class="mt-1 text-xs font-medium text-[var(--brand-2)]">
		Haz clic en el mapa para colocar el pin, o arrástralo. Geocerca {radio} m.
	</p>
{:else}
	<p class="mt-1 text-xs text-slate-500">© OpenStreetMap — geocerca {radio} m</p>
{/if}
<p class="text-xs text-slate-500">© OpenStreetMap</p>
