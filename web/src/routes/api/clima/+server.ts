import { json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';

/** Open-Meteo (E2) — sin llave */
export const GET: RequestHandler = async ({ url, locals }) => {
	if (!locals.session || locals.perfil?.rol !== 'coordinador') {
		return json({ error: 'No autorizado' }, { status: 401 });
	}

	const lat = url.searchParams.get('lat');
	const lng = url.searchParams.get('lng');
	const fecha = url.searchParams.get('fecha'); // YYYY-MM-DD

	if (!lat || !lng || !fecha) {
		return json({ disponible: false, error: 'Faltan parámetros' }, { status: 400 });
	}

	const params = new URLSearchParams({
		latitude: lat,
		longitude: lng,
		daily: 'temperature_2m_max,temperature_2m_min,precipitation_probability_max',
		timezone: 'America/Chihuahua',
		start_date: fecha,
		end_date: fecha
	});

	const controller = new AbortController();
	const timer = setTimeout(() => controller.abort(), 5000);

	try {
		const res = await fetch(`https://api.open-meteo.com/v1/forecast?${params}`, {
			signal: controller.signal
		});
		if (!res.ok) {
			return json({ disponible: false });
		}
		const data = await res.json();
		const max = data?.daily?.temperature_2m_max?.[0];
		const min = data?.daily?.temperature_2m_min?.[0];
		const rain = data?.daily?.precipitation_probability_max?.[0];

		if (max == null || min == null) {
			return json({ disponible: false });
		}

		return json({
			disponible: true,
			temp_max: max,
			temp_min: min,
			prob_lluvia: rain ?? null,
			alerta_calor: max > 38,
			alerta_frio: min < 0
		});
	} catch {
		return json({ disponible: false });
	} finally {
		clearTimeout(timer);
	}
};
