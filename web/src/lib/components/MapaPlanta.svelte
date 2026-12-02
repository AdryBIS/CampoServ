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

	onMount(async () => {
		const L = await import('leaflet');
		if (!mapEl) return;

		// Iconos por defecto de Leaflet (Vite no los resuelve solo)
		// eslint-disable-next-line @typescript-eslint/no-explicit-any
		delete (L.Icon.Default.prototype as any)._getIconUrl;
		L.Icon.Default.mergeOptions({
			iconRetinaUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon-2x.png',
			iconUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon.png',
			shadowUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-shadow.png'
		});

		map = L.map(mapEl).setView([lat, lng], 16);
		L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
			attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>',
			maxZoom: 19
		}).addTo(map);

		marker = L.marker([lat, lng], { draggable: editable }).addTo(map);
		circle = L.circle([lat, lng], {
			radius: radio,
			color: '#1a6b8a',
			fillColor: '#1a6b8a',
			fillOpacity: 0.15
		}).addTo(map);

		if (editable && marker) {
			marker.on('dragend', () => {
				const p = marker!.getLatLng();
				lat = p.lat;
				lng = p.lng;
				circle?.setLatLng(p);
				onMove?.(p.lat, p.lng);
			});
		}
	});

	$effect(() => {
		if (marker && circle && map) {
			const p = { lat, lng };
			marker.setLatLng(p);
			circle.setLatLng(p);
			circle.setRadius(radio);
			map.setView(p);
		}
	});

	onDestroy(() => {
		map?.remove();
	});
</script>

<div class="overflow-hidden rounded-xl border border-slate-200" style={`height:${height}`} bind:this={mapEl}></div>
<p class="mt-1 text-xs text-slate-500">© OpenStreetMap — geocerca {radio} m</p>
