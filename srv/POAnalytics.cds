using {vikas.cds as spiderman} from '../db/CDSView';

service POAnalytics @(path: 'POAnalytics') {

    entity PurchasAnalytics as projection on spiderman.CDSView.POWorklist;

};

//The first block focus on enabling aggregate functions, these annotations are cruicial for fiori app
// tools to properly  recognize the support for ALP app. without then, when we use template
// the service is visible but no entity was available to proceed
annotate POAnalytics.PurchasAnalytics with @(

    Aggregation.ApplySupported               : {

        Transformations       : [
            'aggregate',
            'topcount',
            'bottomcount',
            'identity',
            'concat',
            'groupby',
            'filter',
            'expand',
            'search'
        ],

        GroupableProperties   : [

            CompanyName,
            Country,
            CurrencyCode,
            Status,
            ProductCategory,
            ProductName
        ],

        AggregatableProperties: [
            {
                $type   : 'Aggregation.AggregatablePropertyType',
                Property: GrossAmount,
            },
            {
                $type   : 'Aggregation.AggregatablePropertyType',
                Property: TaxAmount,
            }

        ]
    },
    Analytics.AggregatedProperty #totalAmount: {
        $type               : 'Analytics.AggregatedPropertyType',
        Name                : 'TotalAmount',
        AggregationMethod   : 'sum',
        AggregatableProperty: GrossAmount,
        ![@Common.Label]    : 'My Total'
    },

    Analytics.AggregatedProperty #avgTax     : {
        $type               : 'Analytics.AggregatedPropertyType',
        Name                : 'AverageTax',
        AggregationMethod   : 'avg',
        AggregatableProperty: TaxAmount,
        ![@Common.Label]    : 'My Tax'
    }

);

//The second block is for displaying the chart in the middle of ALP
//one point that wes new to me was use of Dynamic measure as compare to abap cds

annotate POAnalytics.PurchasAnalytics with @(
    //How my chart will be plotted X-axis and Y-axis
    UI.Chart              : {
        $Type              : 'UI.ChartDefinitionType',
        Title              : 'Total Purchase From Company',
        ChartType          : #Column,
        Dimensions         : [
            CompanyName,
            Country,
            ProductCategory,
            ProductName,
            CurrencyCode
        ],
        DimensionAttributes: [{
            $Type    : 'UI.ChartDimensionAttributeType',
            Dimension: CompanyName,
            Role     : #Category

        }],
        DynamicMeasures    : [
            @Analytics.AggregatedProperty #totalAmount,
            @Analytics.AggregatedProperty #avgTax
        ],
        MeasureAttributes  : [{
            $Type         : 'UI.ChartMeasureAttributeType',
            DynamicMeasure: @Analytics.AggregatedProperty #totalAmount,
            Role          : #Axis1
        }]
    },
    //When the app loads, what is the default configuration
    UI.PresentationVariant: {
        $Type         : 'UI.PresentationVariantType',
        Visualizations: [@UI.Chart]
    },
    UI.LineItem           : [
        {
            $Type: 'UI.DataField',
            Value: CompanyName

        },
        {
            $Type: 'UI.DataField',
            Value: ProductCategory

        },
        {
            $Type: 'UI.DataField',
            Value: ProductName

        },
        {
            $Type: 'UI.DataField',
            Value: PurchseOrderId

        },
        {
            $Type: 'UI.DataField',
            Value: GrossAmount

        },
        {
            $Type: 'UI.DataField',
            Value: TaxAmount

        },
        {
            $Type: 'UI.DataField',
            Value: NetAmount

        }
    ],
    UI.SelectionFields    : [
        CompanyName,
        Country,
        CurrencyCode,
        GrossAmount,
        Status,
        ProductCategory,
        NetAmount,
        ItemsPosition
    ]
);

//The third block is for displaying a cisual fitler
//Show a donut chart for country wise purchase as a VF
annotate POAnalytics.PurchasAnalytics with @(
    UI.Chart #VFCountry                : {
        $Type              : 'UI.ChartDefinitionType',
        ChartType          : #Bar,
        Dimensions         : [Country],
        DynamicMeasures    : [@Analytics.AggregatedProperty #totalAmount],
        DimensionAttributes: [{
            $Type    : 'UI.ChartDimensionAttributeType',
            Dimension: Country,
            Role     : #Category
        }],
        MeasureAttributes  : [{
            $Type  : 'UI.ChartMeasureAttributeType',
            Measure: GrossAmount,
            Role   : #Axis1,
        } ]
    },

    UI.PresentationVariant #VFPVCountry: {
        $Type         : 'UI.PresentationVariantType',
        Visualizations: [@UI.Chart #VFCountry, ],
    },
)
{
    Country @Common.ValueList #VFVLCountry : {
        $Type : 'Common.ValueListType',
        CollectionPath : 'PurchasAnalytics',
        Parameters : [{
            $Type : 'Common.ValueListParameterInOut',
            LocalDataProperty : Country,
            ValueListProperty : 'Country',

        }],
        PresentationVariantQualifier : 'VFPVCountry'
    }
   
};

annotate POAnalytics.PurchasAnalytics with @(
    UI.Chart #VFProductCategory                : {
        $Type              : 'UI.ChartDefinitionType',
        ChartType          : #Bar,
        Dimensions         : [ProductCategory],
        DynamicMeasures    : [@Analytics.AggregatedProperty#avgTax],
        DimensionAttributes: [{
            $Type    : 'UI.ChartDimensionAttributeType',
            Dimension: ProductCategory,
            Role     : #Category
        }],
        MeasureAttributes  : [{
            $Type  : 'UI.ChartMeasureAttributeType',
            Measure: TaxAmount,
            Role   : #Axis1,
        }]
    },

    UI.PresentationVariant #VFPVProductCategory: {
        $Type         : 'UI.PresentationVariantType',
        Visualizations: [@UI.Chart #VFProductCategory],
    }
)
{
    ProductCategory @Common.ValueList #VFVLProductCategory  : {
        $Type : 'Common.ValueListType',
        CollectionPath : 'PurchasAnalytics',
        Parameters : [{
            $Type : 'Common.ValueListParameterInOut',
            LocalDataProperty : ProductCategory,
            ValueListProperty : 'ProductCategory'
        }],
        PresentationVariantQualifier : 'VFPVProductCategory'
    }
   
};
