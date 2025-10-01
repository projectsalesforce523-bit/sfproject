const fs = require('fs');
const path = require('path');

console.log('\n===========================================');
console.log('   SALESFORCE AIRLINE MANAGEMENT SYSTEM   ');
console.log('===========================================\n');

const checkFile = (filePath, description) => {
    if (fs.existsSync(filePath)) {
        console.log(`✅ ${description}`);
        return true;
    } else {
        console.log(`❌ Missing: ${description}`);
        return false;
    }
};

const checkDirectory = (dirPath, description) => {
    if (fs.existsSync(dirPath) && fs.statSync(dirPath).isDirectory()) {
        const files = fs.readdirSync(dirPath);
        console.log(`✅ ${description} (${files.length} items)`);
        return true;
    } else {
        console.log(`❌ Missing: ${description}`);
        return false;
    }
};

console.log('📋 PROJECT STRUCTURE VALIDATION:\n');

checkFile('sfdx-project.json', 'SFDX Project Configuration');
checkFile('package.xml', 'Package Manifest');
checkFile('.forceignore', 'Force Ignore File');

console.log('\n📦 CUSTOM OBJECTS:\n');

const objectsPath = 'force-app/main/default/objects';
if (fs.existsSync(objectsPath)) {
    const objects = fs.readdirSync(objectsPath).filter(f => f.endsWith('__c'));
    objects.forEach(obj => {
        const objPath = path.join(objectsPath, obj);
        const fieldsPath = path.join(objPath, 'fields');
        const fieldCount = fs.existsSync(fieldsPath) ? fs.readdirSync(fieldsPath).length : 0;
        console.log(`   ${obj.replace('__c', '')} - ${fieldCount} fields`);
    });
}

console.log('\n⚙️  APEX CLASSES:\n');

const classesPath = 'force-app/main/default/classes';
if (fs.existsSync(classesPath)) {
    const classes = fs.readdirSync(classesPath).filter(f => f.endsWith('.cls'));
    console.log(`   Found ${classes.length} Apex classes`);
    classes.forEach(cls => console.log(`   - ${cls.replace('.cls', '')}`));
}

console.log('\n⚡ LIGHTNING WEB COMPONENTS:\n');

const lwcPath = 'force-app/main/default/lwc';
if (fs.existsSync(lwcPath)) {
    const components = fs.readdirSync(lwcPath);
    console.log(`   Found ${components.length} LWC components`);
    components.forEach(comp => console.log(`   - ${comp}`));
}

console.log('\n📤 DEPLOYMENT INSTRUCTIONS:\n');
console.log('To deploy this project to your Salesforce Org:\n');
console.log('1. Install Salesforce CLI: npm install -g @salesforce/cli');
console.log('2. Authenticate to your org: sf org login web');
console.log('3. Deploy the project: sf project deploy start');
console.log('4. Run tests: sf apex run test --test-level RunLocalTests\n');

console.log('===========================================');
console.log('Project validation complete!');
console.log('===========================================\n');
