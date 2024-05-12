self.addEventListener('message', function (e) {
  let results = JSON.parse(e.data) // accept message
  self.importScripts(results.resourceLoc + '/drp_deps/promisePolyfill.js') // import scripts
  self.importScripts(results.resourceLoc + '/drp_deps/jsforce.js')

  var conn = new jsforce.Connection({ accessToken: results.sessionId }) // create connection
  let expiredNamespaces = results.namespacePrefixes

  let interpretMetadata = function (metadata, listData) { // the heart of the ocean
    if (!(metadata instanceof Array)) metadata = [metadata] // since we are making metadata calls in batches of ten, if an org has 11 objects, the last one comes back as an {} and not an [{}]
    let fieldCounts = {}
    let p = new Promise(function (resolve, reject) {
      conn.tooling.sobject('FieldDefinition')
        .find(
          {
            'EntityDefinition.QualifiedApiName': { $in: metadata.map(function(item) { return item.fullName}) }, IsFieldHistoryTracked: true
          },
          {
            DurableId: 1, 'EntityDefinition.QualifiedApiName': 1
          })
        .execute(function (err, results) {
          results.forEach(function (field) {
            if (!fieldCounts[field.EntityDefinition.QualifiedApiName]) fieldCounts[field.EntityDefinition.QualifiedApiName] = 1
            else fieldCounts[field.EntityDefinition.QualifiedApiName]++
          })
          resolve(fieldCounts)
        }
      )
    });
    return p.then(
      function (fieldCounts) {
        return new Promise(function (resolve, reject) {
          var newMetadata = metadata.map(function (item) {
            // count the number of fields tracked
            let numFieldsTracked = 0
            if (fieldCounts[item.fullName] && item.enableHistory !== 'false') {
              numFieldsTracked = fieldCounts[item.fullName]
            }

            // getting objectIdFromEntityDefenitionTable
            let matchedListObject = listData.filter(function (ldItem) {
              return ldItem.fullName === item.fullName || ldItem.namespacePrefix + '__' + ldItem.fullName === item.fullName
            })[0]

            // history retention policy
            let archiveAfterMonths = 18
            let archiveRetentionYears = 10
            let gracePeriodDays = 1
            let description = ''
            if (item.historyRetentionPolicy) {
              archiveAfterMonths = item.historyRetentionPolicy.archiveAfterMonths || 18
              archiveRetentionYears = item.historyRetentionPolicy.archiveRetentionYears || 10
              gracePeriodDays = item.historyRetentionPolicy.gracePeriodDays || 1
              description = item.historyRetentionPolicy.description || ''
            }

            return {
              isChanged: false,
              expanded: false,
              name: item.fullName,
              label: item.label,
              numFieldsTracked: numFieldsTracked,
              objectIdFromEntityDefinitionTable: matchedListObject.id || matchedListObject.fullName,
              enableHistory: item.enableHistory === 'true' || numFieldsTracked > 0,
              archiveAfterMonths: archiveAfterMonths,
              archiveRetentionYears: archiveRetentionYears,
              gracePeriodDays: gracePeriodDays,
              description: description
            }
          })
          self.postMessage(JSON.stringify(newMetadata))
          resolve()
        })
      })
  }

  let metadataReadPromise = function (conn, records, listData) {
    return new Promise(function (resolve, reject) {
      conn.metadata.read('CustomObject', records, function (err, metadata) {
        if (err) { return new Error(err) }
        resolve(interpretMetadata(metadata, listData))
      })
    }).then(function(promise) {
      return promise
    })
  }

  let listQuery = function () {
    var types = [{ type: 'CustomObject', folder: null }]
    return new Promise(function (resolve, reject) {
      conn.metadata.list(types, '42.0', function (err, metadata) {
        if (err) return reject(err)
        else resolve(metadata)
      })
    })
  }

  listQuery().then(function (metadata) {
    let allowedFullNames = ['ACCOUNT',
      'CASE',
      'CONTACT',
      'INDIVIDUAL',
      'LEAD',
      'OPPORTUNITY',
      'ASSET',
      'ENTITLEMENT',
      'SERVICECONTRACT',
      'CONTRACTLINEITEM',
      'SOLUTION',
      'PRODUCT2',
      'PRICEBOOK2']
    /* filtering for objects from the metadata list call who are:
        a custom object not from an expired namespace or
        a standard object whos fullName matches on of the names in the array above or
    */
    let fullNames = metadata.filter(function (item) {
      return expiredNamespaces.indexOf(item.namespacePrefix) === -1 && (allowedFullNames.indexOf(item.fullName.toUpperCase()) !== -1 || item.fullName.indexOf('__c') !== -1)
    }).map(function (item) {
      if (item.namespacePrefix && !(item.fullName.indexOf(item.namespacePrefix) > -1)) {
        return item.namespacePrefix + '__' + item.fullName
      } else {
        return item.fullName
      }
    })
    // keeping data from the original list call that won't come back on the metadata read call
    let listData = metadata
      .filter(function (item) {
        return expiredNamespaces.indexOf(item.namespacePrefix) === -1 && (allowedFullNames.indexOf(item.fullName.toUpperCase()) !== -1 || item.fullName.indexOf('__c') !== -1)
      })
    // send the total back for progress bar purposes
    self.postMessage(JSON.stringify({ 'total': listData.length }))

    var length = Math.ceil(fullNames.length / 10)
    let promises = []
    for (var i = 0; i < length; i++) {
      var records = fullNames.slice(i * 10, (i * 10) + 10)  // splitting the filtered names from the list call in batches of ten
      promises.push(metadataReadPromise(conn, records, listData)) // creating promises with those records
    }
    
    console.time('metadata.read promises')
    return Promise.all(promises)
  }).then(function () {
    console.timeEnd('metadata.read promises')
    self.postMessage('end')
  }).catch(function (error) {
    console.error('error getting something: ', error)
  })
}, false)
