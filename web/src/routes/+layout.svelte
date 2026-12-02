<script lang="ts">
	import './layout.css';
	import favicon from '#lib/assets/favicon.svg';
	import type { LayoutProps } from './$types';

	let { children }: LayoutProps = $props();
</script>

<svelte:head>
	<title>CampoServ — SINSA</title>
	<link rel="icon" href={favicon} />
	<meta name="description" content="Gestión de servicio técnico en campo — Servicios Industriales del Norte" />
</svelte:head>

{@render children()}
