import { defineRouteMiddleware } from "@astrojs/starlight/route-data";
import { areaNavigation } from "./lib/sidebar-area";

export const onRequest = defineRouteMiddleware((context) => {
  const route = context.locals.starlightRoute;
  Object.assign(route, areaNavigation(route.sidebar, route.pagination));
});
