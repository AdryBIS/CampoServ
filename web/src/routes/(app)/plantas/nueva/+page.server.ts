import { fail, redirect } from '@sveltejs/kit';
import type { Actions } from './$types';

export const actions: Actions = {
	default: async ({ request, locals }) => {
		const form = await request.formData();
		const nombre = String(form.get('nombre') ?? '').trim();
		const cliente = String(form.get('cliente') ?? '').trim();
		const correo_contacto = String(form.get('correo_contacto') ?? '').trim();
		const direccion = String(form.get('direccion') ?? '').trim();
		const latitud = Number(form.get('latitud'));
		const longitud = Number(form.get('longitud'));

		if (!nombre || !cliente || !correo_contacto || !direccion) {
			return fail(400, { error: 'Completa todos los campos.', values: Object.fromEntries(form) });
		}
		if (!Number.isFinite(latitud) || !Number.isFinite(longitud)) {
			return fail(400, {
				error: 'Ubica la planta en el mapa (botón Ubicar o coordenadas manuales).',
				values: Object.fromEntries(form)
			});
		}

		const { error } = await locals.supabase.from('plantas').insert({
			nombre,
			cliente,
			correo_contacto,
			direccion,
			latitud,
			longitud,
			geocerca_metros: 150
		});

		if (error) {
			return fail(500, { error: error.message, values: Object.fromEntries(form) });
		}

		redirect(303, '/plantas');
	}
};
