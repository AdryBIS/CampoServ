import { redirect } from '@sveltejs/kit';
import type { LayoutServerLoad } from './$types';

export const load: LayoutServerLoad = async ({ locals }) => {
	if (!locals.session || !locals.perfil) {
		redirect(303, '/login');
	}
	if (locals.perfil.rol !== 'coordinador') {
		redirect(303, '/login?aviso=rol');
	}
	return {
		perfil: locals.perfil
	};
};
