import { json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';

/** Nominatim (E1) — máx 1 req/s, User-Agent identificable */
export const GET: RequestHandler = async ({ url, locals }) => {
	if (!locals.session || locals.perfil?.rol !== 'coordinador') {
		return json({ error: 'No autorizado' }, { status: 401 });
	}

	const lat = url.searchParams.get('lat');
	const lng = url.searchParams.get('lng');
	const q = url.searchParams.get('q')?.trim();
	if (!q && (!lat || !lng)) return json({ error: 'Falta la dirección o coordenadas' }, { status: 400 });

	const isReverse = Boolean(lat && lng && !q);
	const params = new URLSearchParams(
		isReverse
			? {
					lat: String(lat),
					lon: String(lng),
					format: 'json',
					zoom: '18',
					addressdetails: '1'
				}
			: {
					q: String(q),
					format: 'json',
					limit: '1',
					countrycodes: 'mx'
				}
	);

	const controller = new AbortController();
	const timer = setTimeout(() => controller.abort(), 5000);

	try {
		const endpoint = isReverse ? 'reverse' : 'search';
		const res = await fetch(`https://nominatim.openstreetmap.org/${endpoint}?${params}`, {
			headers: {
				'User-Agent': 'CampoServ/1.0 (SINSA Chihuahua; proyecto-academico-UACH)'
			},
			signal: controller.signal
		});
		if (!res.ok) {
			return json({ found: false, error: 'Nominatim no respondió' }, { status: 502 });
		}

		if (isReverse) {
			const data = (await res.json()) as { lat: string; lon: string; display_name: string } | null;
			if (!data?.display_name) return json({ found: false });
			return json({
				found: true,
				lat: Number(data.lat),
				lng: Number(data.lon),
				display: data.display_name
			});
		}

		const data = (await res.json()) as Array<{ lat: string; lon: string; display_name: string }>;
		if (!data.length) return json({ found: false });
		return json({ found: true, lat: Number(data[0].lat), lng: Number(data[0].lon), display: data[0].display_name });
	} catch {
		return json({ found: false, error: 'Tiempo de espera agotado' }, { status: 504 });
	} finally {
		clearTimeout(timer);
	}
};
