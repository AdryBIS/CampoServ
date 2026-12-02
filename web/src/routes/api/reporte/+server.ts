import { json } from '@sveltejs/kit';
import { BREVO_API_KEY, MAIL_FROM } from '$app/env/private';
import { SUPABASE_URL } from '$app/env/public';
import { formatFechaHoraMX } from '#lib/date';
import type { RequestHandler } from './$types';

/** Envío de reporte por Brevo desde el servidor (HU-10) */
export const POST: RequestHandler = async ({ request, locals }) => {
	if (!locals.session || locals.perfil?.rol !== 'coordinador') {
		return json({ error: 'No autorizado' }, { status: 401 });
	}

	const body = await request.json();
	const ordenId = body?.ordenId as string | undefined;
	if (!ordenId) return json({ error: 'Falta ordenId' }, { status: 400 });

	const { data: orden, error } = await locals.supabase
		.from('ordenes')
		.select(
			`
			*,
			plantas ( nombre, cliente, correo_contacto, direccion ),
			perfiles:tecnico_id ( nombre ),
			evidencias ( etiqueta, storage_path )
		`
		)
		.eq('id', ordenId)
		.single();

	if (error || !orden) {
		return json({ error: 'Orden no encontrada' }, { status: 404 });
	}
	if (orden.estado !== 'COMPLETADA') {
		return json({ error: 'Solo se puede reportar una orden COMPLETADA' }, { status: 400 });
	}

	if (!BREVO_API_KEY) {
		return json(
			{ error: 'Falta BREVO_API_KEY en variables de entorno del servidor' },
			{ status: 500 }
		);
	}

	const fotos = (orden.evidencias ?? [])
		.map((e: { etiqueta: string; storage_path: string }) => {
			const url = `${SUPABASE_URL}/storage/v1/object/public/evidencias/${e.storage_path}`;
			return `<li><strong>${e.etiqueta}:</strong> <a href="${url}">${url}</a></li>`;
		})
		.join('');

	const html = `
		<div style="font-family:Segoe UI,Arial,sans-serif;max-width:560px;margin:0 auto;color:#14212b">
			<h1 style="color:#0b3d5c;font-size:22px">Reporte de servicio — CampoServ</h1>
			<p>Estimado(a) contacto de <strong>${orden.plantas.cliente}</strong>,</p>
			<p>Adjuntamos el resumen del servicio realizado en <strong>${orden.plantas.nombre}</strong>.</p>
			<ul>
				<li><strong>Folio:</strong> ${orden.folio}</li>
				<li><strong>Planta:</strong> ${orden.plantas.nombre}</li>
				<li><strong>Dirección:</strong> ${orden.plantas.direccion}</li>
				<li><strong>Técnico:</strong> ${orden.perfiles?.nombre ?? '—'}</li>
				<li><strong>Llegada:</strong> ${formatFechaHoraMX(orden.hora_llegada)}</li>
				<li><strong>Cierre:</strong> ${formatFechaHoraMX(orden.hora_cierre)}</li>
			</ul>
			<p><strong>Notas del técnico:</strong><br/>${(orden.notas ?? '—').replace(/\n/g, '<br/>')}</p>
			<p><strong>Evidencias:</strong></p>
			<ul>${fotos || '<li>Sin fotos</li>'}</ul>
			<p style="color:#64748b;font-size:12px">Servicios Industriales del Norte (SINSA) · CampoServ</p>
		</div>
	`;

	const mailFrom = MAIL_FROM ?? 'CampoServ <noreply@camposerv.local>';
	const [nombreFrom, ...restFrom] = mailFrom.replace(/>/, '').split('<');
	const emailFrom = restFrom.join('<').trim() || 'noreply@camposerv.local';
	const nameFrom = nombreFrom.trim() || 'CampoServ';

	const sendRes = await fetch('https://api.brevo.com/v3/smtp/email', {
		method: 'POST',
		headers: {
			accept: 'application/json',
			'content-type': 'application/json',
			'api-key': BREVO_API_KEY
		},
		body: JSON.stringify({
			sender: { name: nameFrom, email: emailFrom },
			to: [{ email: orden.plantas.correo_contacto, name: orden.plantas.cliente }],
			subject: `Reporte de servicio ${orden.folio} — ${orden.plantas.nombre}`,
			htmlContent: html
		})
	});

	if (!sendRes.ok) {
		const detail = await sendRes.text();
		return json({ error: `Error al enviar correo: ${detail}` }, { status: 502 });
	}

	const ahora = new Date().toISOString();
	await locals.supabase.from('ordenes').update({ reporte_enviado_en: ahora }).eq('id', ordenId);

	return json({ ok: true, enviado_en: ahora });
};
