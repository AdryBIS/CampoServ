import { fail, redirect } from '@sveltejs/kit';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const [{ data: plantas }, { data: tecnicos }] = await Promise.all([
		locals.supabase.from('plantas').select('id, nombre, cliente, latitud, longitud').order('nombre'),
		locals.supabase.from('perfiles').select('id, nombre, correo').eq('rol', 'tecnico').order('nombre')
	]);
	return { plantas: plantas ?? [], tecnicos: tecnicos ?? [] };
};

export const actions: Actions = {
	default: async ({ request, locals }) => {
		const form = await request.formData();
		const planta_id = String(form.get('planta_id') ?? '');
		const tecnico_id = String(form.get('tecnico_id') ?? '');
		const descripcion = String(form.get('descripcion') ?? '').trim();
		const fecha_programada = String(form.get('fecha_programada') ?? '');
		const clima_temp_max = form.get('clima_temp_max');
		const clima_temp_min = form.get('clima_temp_min');
		const clima_prob_lluvia = form.get('clima_prob_lluvia');
		const clima_disponible = String(form.get('clima_disponible') ?? 'false') === 'true';

		if (!planta_id || !tecnico_id || !descripcion || !fecha_programada) {
			return fail(400, { error: 'Completa planta, técnico, fecha y descripción.' });
		}

		const { error } = await locals.supabase.from('ordenes').insert({
			planta_id,
			tecnico_id,
			descripcion,
			fecha_programada,
			estado: 'ASIGNADA',
			clima_disponible,
			clima_temp_max: clima_disponible && clima_temp_max !== '' ? Number(clima_temp_max) : null,
			clima_temp_min: clima_disponible && clima_temp_min !== '' ? Number(clima_temp_min) : null,
			clima_prob_lluvia:
				clima_disponible && clima_prob_lluvia !== '' ? Number(clima_prob_lluvia) : null
		});

		if (error) return fail(500, { error: error.message });
		redirect(303, '/tablero');
	}
};
