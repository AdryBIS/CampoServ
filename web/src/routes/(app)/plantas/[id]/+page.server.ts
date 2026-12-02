import { error, fail, redirect } from '@sveltejs/kit';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ params, locals }) => {
	const { data, error: err } = await locals.supabase
		.from('plantas')
		.select('*')
		.eq('id', params.id)
		.single();
	if (err || !data) error(404, 'Planta no encontrada');
	return { planta: data };
};

export const actions: Actions = {
	default: async ({ request, params, locals }) => {
		const form = await request.formData();
		const payload = {
			nombre: String(form.get('nombre') ?? '').trim(),
			cliente: String(form.get('cliente') ?? '').trim(),
			correo_contacto: String(form.get('correo_contacto') ?? '').trim(),
			direccion: String(form.get('direccion') ?? '').trim(),
			latitud: Number(form.get('latitud')),
			longitud: Number(form.get('longitud'))
		};

		if (!payload.nombre || !payload.cliente || !payload.correo_contacto || !payload.direccion) {
			return fail(400, { error: 'Completa todos los campos.' });
		}

		const { error: err } = await locals.supabase
			.from('plantas')
			.update(payload)
			.eq('id', params.id);

		if (err) return fail(500, { error: err.message });
		redirect(303, '/plantas');
	}
};
