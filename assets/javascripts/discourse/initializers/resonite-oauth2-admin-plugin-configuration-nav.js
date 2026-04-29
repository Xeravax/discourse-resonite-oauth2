import { withPluginApi } from "discourse/lib/plugin-api";

const PLUGIN_ID = "discourse-resonite-oauth2";

export default {
  name: "resonite-oauth2-admin-plugin-configuration-nav",

  initialize(container) {
    const currentUser = container.lookup("service:current-user");
    if (!currentUser?.admin) {
      return;
    }

    withPluginApi((api) => {
      api.setAdminPluginIcon(PLUGIN_ID, "key");
    });
  },
};
