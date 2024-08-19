/**
 * Copyright © 2016 salesforce.com, inc. All rights reserved.
 * @copyright This document contains proprietary and confidential information and shall not be reproduced,
 * transferred, or disclosed to others, without the prior written consent of Salesforce.
 * @description health cloud js utilities
 * @since 204
 */
(function(window){
 	'use strict';
	
	function healthCloud(){
    	var _healthCloud = {};
    
    	/*
     	 * Reads a query parameter value from the url
         */
    	_healthCloud.getUrlQueryParameter = function(name){
        	var match = RegExp('[?&]' + name + '=([^&]*)').exec(window.location.search);
        	return match && decodeURIComponent(match[1].replace(/\+/g, ' '));
    	};
    
    	return _healthCloud;
  	}

  	if(typeof(window.healthCloud) === 'undefined'){
    	window.healthCloud = healthCloud();
  	}
})(window);