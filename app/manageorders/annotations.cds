using CatalogService as service from '../../srv/CatalogService';

annotate service.PurchaseOrderSet with @(
    //Header info to get title on table and next screen top section
    UI.HeaderInfo         : {
        TypeName      : 'Purchase Order',
        TypeNamePlural: 'Purchase Orders',
        Title         : {Value: PO_ID},
        Description   : {Value: PARTNER_GUID.COMPANY_NAME}
    },


    // this anotation will add filter bar for data filtering
    UI.SelectionFields    : [
        PO_ID,
        PARTNER_GUID.COMPANY_NAME,
        PARTNER_GUID.ADDRESS_GUID.COUNTRY,
        GROSS_AMOUNT,
        OVERALL_STATUS
    ],

    // This will add columns to the table
    UI.LineItem           : [
        {
            $Type: 'UI.DataField',
            Value: PO_ID,
        },
        {
            $Type: 'UI.DataField',
            Value: PARTNER_GUID.COMPANY_NAME,
        },
        {
            $Type: 'UI.DataField',
            Value: PARTNER_GUID.ADDRESS_GUID.COUNTRY,
        },
        {
            $Type: 'UI.DataField',
            Value: GROSS_AMOUNT,
        },
        {
            $Type : 'UI.DataFieldForAction',
            Action: 'CatalogService.boost',
            Label : 'Boost',
            Inline: true,
        },
        {
            $Type      : 'UI.DataField',
            Criticality: Superman,
            Value      : OVERALL_STATUS,
        },
    ],

    // Tab strip = Facet
    UI.Facets             : [
        {
            $Type : 'UI.CollectionFacet',
            Label : 'Details',
            Facets: [
                {
                    $Type : 'UI.ReferenceFacet',
                    Target: '@UI.Identification',
                    Label : 'Basic Info',
                },
                {
                    $Type : 'UI.ReferenceFacet',
                    Target: '@UI.FieldGroup#ironman',
                    Label : 'Price Info'
                },
                {
                    $Type : 'UI.ReferenceFacet',
                    Target: '@UI.FieldGroup#batman',
                    Label : 'Additional Info'
                },
            ]
        },
        {
            $Type : 'UI.ReferenceFacet',
            Target: 'Items/@UI.LineItem',
            Label : 'PO Items'
        }
    ],
    UI.Identification     : [
        {
            $Type: 'UI.DataField',
            Value: PO_ID,
        },
        {
            $Type: 'UI.DataField',
            Value: PARTNER_GUID_NODE_KEY,
        },
        {
            $Type: 'UI.DataField',
            Value: LIFECYCLE_STATUS,
        },
    ],
    UI.FieldGroup #ironman: {Data: [
        {
            $Type: 'UI.DataField',
            Value: GROSS_AMOUNT,
        },
        {
            $Type: 'UI.DataField',
            Value: NET_AMOUNT,
        },
        {
            $Type: 'UI.DataField',
            Value: TAX_AMOUNT,
        },
    ],

    },
    UI.FieldGroup #batman : {Data: [
        {
            $Type: 'UI.DataField',
            Value: CURRENCY_code,
        },
        {
            $Type: 'UI.DataField',
            Value: OVERALL_STATUS,
        },
        {
            $Type: 'UI.DataField',
            Value: NOTE,
        },

    ]}
);

annotate service.PurchaseOrderItemSet with @(
    UI.HeaderInfo    : {
        TypeName      : 'PO Item',
        TypeNamePlural: 'PO Items',
        Title         : {Value: PO_ITEM_POS},
        Description   : {Value: PRODUCT_GUID.DESCRIPTION},
    },

    UI.Facets        : [{
        $Type : 'UI.ReferenceFacet',
        Target: '@UI.Identification',
        Label : 'Item Details'
    }, ],

    UI.Identification: [
        {
            $Type: 'UI.DataField',
            Value: PO_ITEM_POS,
        },
        {
            $Type: 'UI.DataField',
            Value: PRODUCT_GUID_NODE_KEY,
        },
        {
            $Type: 'UI.DataField',
            Value: GROSS_AMOUNT,
        },
        {
            $Type: 'UI.DataField',
            Value: NET_AMOUNT,
        },
        {
            $Type: 'UI.DataField',
            Value: TAX_AMOUNT,
        },
        {
            $Type: 'UI.DataField',
            Value: CURRENCY_code,
        },
    ],


    UI.LineItem      : [
        {
            $Type: 'UI.DataField',
            Value: PO_ITEM_POS,
        },
        {
            $Type: 'UI.DataField',
            Value: PRODUCT_GUID.DESCRIPTION,
        },
        {
            $Type: 'UI.DataField',
            Value: GROSS_AMOUNT,
        },
        {
            $Type: 'UI.DataField',
            Value: TAX_AMOUNT,
        },
        {
            $Type: 'UI.DataField',
            Value: CURRENCY_code,
        },
    ]
);


annotate service.PurchaseOrderSet with {
    @Common: {Text: NOTE}
    PO_ID;
    @Common: {
        Text                    : OVERALL.text,
        ValueList               : {
            $Type         : 'Common.ValueListType',
            CollectionPath: 'StatusCodeSet',
            Parameters    : [{
                $Type            : 'Common.ValueListParameterInOut',
                LocalDataProperty: OVERALL_STATUS,
                ValueListProperty: 'STATUS',
            }]
        },
        ValueListWithFixedValues: true,
    }
    OVERALL;

    @Common          : {Text: PARTNER_GUID.COMPANY_NAME, }
    @Valuelist.entity: service.BusinessPartnerSet
    PARTNER_GUID;
};

annotate service.PurchaseOrderItemSet with {
    @Common          : {Text: PRODUCT_GUID.DESCRIPTION}
    @Valuelist.entity: service.ProductSet
    PRODUCT_GUID;
};

annotate service.StatusCodeSet with {
    @Common: {
        Text                    : text,
        Text.@UI.TextArrangement: #TextFirst
    }
    STATUS;

};

//Definition of value help for BP
@cds.odata.valuelist
annotate service.BusinessPartner with @(UI.Identification: [{
    $Type: 'UI.DataField',
    Value: COMPANY_NAME,
}, ]);

//Definition of value help for Product data
@cds.odata.valuelist
annotate service.ProductSet with @(UI.Identification: [{
    $Type: 'UI.DataField',
    Value: DESCRIPTION,
}, ]);
