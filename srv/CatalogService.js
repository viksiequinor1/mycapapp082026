const cds = require('@sap/cds');
const { json } = require('@sap/cds/lib/compile/parse');

module.exports = class CatalogService extends cds.ApplicationService {
  init() {

    const { EmployeeSet, ProductSet, BusinessPartner, AddressSet, PurchaseOrderSet, PurchaseOrderItemSet } = cds.entities('CatalogService')

    //Non Instance bound function 
    this.on('mostExpensivePO', async (req) => {

      const top = req.data.top;
      //Get the tx API
      const tx = cds.tx(req);
      //Get the top 3 most expensice products
      const response = await tx.read(PurchaseOrderSet).orderBy({ GROSS_AMOUNT: 'desc' }).limit(top);
      return response;
    });


    this.on('boost', async (req) => {
      try {
        //Extract the primary key of data which was passed when action was invoked
        let primaryKey = req.params[0];
        console.log("aaya kya", JSON.stringify(primaryKey));
        //CDS QL
        //Get the cds transaction api object
        const tx = cds.tx(req);
        // CDS QL to change the data in the database
        // Update table set  gross_amount = gross amount + 20000 where node_key = PK
        await tx.update(PurchaseOrderSet).with({
          GROSS_AMOUNT: { '+=': 20000 },
          NOTE: 'Boosted!'
        }).where(primaryKey);
        //Query data which is now updated in databse 
        return await tx.read(PurchaseOrderSet), where(primaryKey);

      } catch (error) {
        return new Error(error);
      }

    });

    this.on('getDefaultOrderData', async (req) => {
      return {
        OVERALL_STATUS: 'P',
        LIFECYCLE_STATUS: 'N',
      }
    });

    this.before(['CREATE', 'UPDATE'], EmployeeSet, async (req) => {
      //console.log('Before CREATE/UPDATE EmployeeSet', req.data)
      if (parseFloat(req.data.salaryAmount) > 1000000) {
        req.error(500, "Hey User, Emploee should not be given salary more than 1000000");
      }

    })
    this.after('READ', EmployeeSet, async (employeeSet, req) => {
      console.log('After READ EmployeeSet', employeeSet)
    })
    this.before(['CREATE', 'UPDATE'], ProductSet, async (req) => {
      console.log('Before CREATE/UPDATE ProductSet', req.data)
    })
    this.after('READ', ProductSet, async (productSet, req) => {
      console.log('After READ ProductSet', productSet)
    })
    this.before(['CREATE', 'UPDATE'], BusinessPartner, async (req) => {
      console.log('Before CREATE/UPDATE BusinessPartner', req.data)
    })
    this.after('READ', BusinessPartner, async (businessPartner, req) => {
      console.log('After READ BusinessPartner', businessPartner)
    })
    this.before(['CREATE', 'UPDATE'], AddressSet, async (req) => {
      console.log('Before CREATE/UPDATE AddressSet', req.data)
    })
    this.after('READ', AddressSet, async (addressSet, req) => {
      console.log('After READ AddressSet', addressSet)
    })
    this.before(['CREATE'], PurchaseOrderSet, async (req) => {   //, 'UPDATE'
      console.log('Before CREATE/UPDATE PurchaseOrderSet', req.data)
      if (!req.data.PO_ID) {
        return req.error(500, "Please enter the PO_ID atleast!");
      }
    })
    this.after('READ', PurchaseOrderSet, async (purchaseOrderSet, req) => {
      //console.log('After READ PurchaseOrderSet', purchaseOrderSet)
      for (let i = 0; i < purchaseOrderSet.length; i++) {
        const element = purchaseOrderSet[i];
        if (!element.NOTE) {
          element.NOTE = "Not Found!";
        }
      }
    })
    this.before(['CREATE', 'UPDATE'], PurchaseOrderItemSet, async (req) => {
      console.log('Before CREATE/UPDATE PurchaseOrderItemSet', req.data)
    })
    this.after('READ', PurchaseOrderItemSet, async (purchaseOrderItemSet, req) => {
      console.log('After READ PurchaseOrderItemSet', purchaseOrderItemSet)
    })


    return super.init()
  }
}
