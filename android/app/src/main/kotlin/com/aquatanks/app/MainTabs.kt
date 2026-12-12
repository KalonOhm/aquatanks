package com.aquatanks.app

import dev.hotwire.navigation.navigator.NavigatorConfiguration
import dev.hotwire.navigation.tabs.HotwireBottomTab

// Each tab shows a Rails page and keeps its own back stack
val mainTabs = listOf(
    tab("Tanks", "/aquariums", R.drawable.ic_tab_tanks, R.id.tanks_navigator_host),
    tab("Species", "/species", R.drawable.ic_tab_species, R.id.species_navigator_host),
    tab("Me", "/me", R.drawable.ic_tab_me, R.id.me_navigator_host),
)

private fun tab(title: String, path: String, iconResId: Int, navigatorHostId: Int) = HotwireBottomTab(
    title = title,
    iconResId = iconResId,
    configuration = NavigatorConfiguration(
        name = title.lowercase(),
        startLocation = BuildConfig.BASE_URL + path,
        navigatorHostId = navigatorHostId
    )
)
