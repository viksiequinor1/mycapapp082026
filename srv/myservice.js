const cds = require('@sap/cds')

module.exports = class myservice extends cds.ApplicationService { init() {

  this.on ('story', async (req) => {
    console.log('On story', req.data)
    let storyType = req.data.name;
    switch (storyType) {
        case "crow" : return(`Once upon a time there was a crow!`);
        case "king" : return(`Once upon a time there was a kind king!`);
        default     : return("please send parameter as ?name = `type e.g. king, corw` ");
    };
  })

  return super.init()
}}
