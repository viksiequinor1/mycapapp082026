sap.ui.define([
    "sap/fe/test/JourneyRunner",
	"po/ana/poanalytics/test/integration/pages/PurchasAnalyticsList.gen",
	"po/ana/poanalytics/test/integration/pages/PurchasAnalyticsObjectPage.gen"
], function (JourneyRunner, PurchasAnalyticsListGenerated, PurchasAnalyticsObjectPageGenerated) {
    'use strict';

    const runner = new JourneyRunner({
        launchUrl: sap.ui.require.toUrl('po/ana/poanalytics') + '/test/flp.html#app-preview',
        pages: {
			onThePurchasAnalyticsListGenerated: PurchasAnalyticsListGenerated,
			onThePurchasAnalyticsObjectPageGenerated: PurchasAnalyticsObjectPageGenerated
        },
        async: true
    });

    return runner;
});

