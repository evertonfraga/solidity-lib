// SPDX-License-Identifier: MIT
pragma solidity ^0.8.21;

import "forge-std/Test.sol";
import "forge-std/console.sol";

import {ECDSA384} from "./contracts/libs/crypto/ECDSA384.sol";
import {ECDSA384Mock} from "./contracts/mock/libs/crypto/ECDSA384Mock.sol";

contract ECDSA384Test is Test {
    ECDSA384Mock public ecdsa384Mock;
    
    // Test data for SECP384r1
    bytes constant SECP384R1_MESSAGE = hex"308203cfa0030201020204492f01a0300a06082a8648ce3d0403023041310b3009060355040613024742310e300c060355040a1305554b4b50413122302006035504031319436f756e747279205369676e696e6720417574686f72697479301e170d3232303830313030303030305a170d3333313230313030303030305a305c310b3009060355040613024742311b3019060355040a1312484d2050617373706f7274204f6666696365310f300d060355040b13064c6f6e646f6e311f301d06035504031316446f63756d656e74205369676e696e67204b657920363082014b3082010306072a8648ce3d02013081f7020101302c06072a8648ce3d0101022100ffffffff00000001000000000000000000000000ffffffffffffffffffffffff305b0420ffffffff00000001000000000000000000000000fffffffffffffffffffffffc04205ac635d8aa3a93e7b3ebbd55769886bc651d06b0cc53b0f63bce3c3e27d2604b031500c49d360886e704936a6678e1139d26b7819f7e900441046b17d1f2e12c4247f8bce6e563a440f277037d812deb33a0f4a13945d898c2964fe342e2fe1a7f9b8ee7eb4a7c0f9e162bce33576b315ececbb6406837bf51f5022100ffffffff00000000ffffffffffffffffbce6faada7179e84f3b9cac2fc63255102010103420004369b6087115805a184e0a04e522acc1c58959aa0c9b19d80c8dd293fdd504ec0675381123b71874d105693f18105022fe4eb9ac7c2dfbcdcc58cbd7351d263d4a38201a4308201a030420603551d11043b30398125646f63756d656e742e746563686e6f6c6f677940686f6d656f66666963652e676f762e756ba410300e310c300a06035504071303474252302b0603551d1004243022800f32303232303830313030303030305a810f32303232313130343030303030305a300e0603551d0f0101ff04040302078030630603551d12045c305aa410300e310c300a06035504071303474252811f646f63756d656e742e746563686e6f6c6f677940686d706f2e676f762e756b8125646f63756d656e742e746563686e6f6c6f677940686f6d656f66666963652e676f762e756b3019060767810801010602040e300c020100310713015013025054305d0603551d1f045630543052a050a04e862068747470733a2f2f686d706f2e676f762e756b2f637363612f4742522e63726c862a68747470733a2f2f706b64646f776e6c6f6164312e6963616f2e696e742f43524c732f4742522e63726c301f0603551d23041830168014499e4730278520c57cfc118024e14c1562a249d6301d0603551d0e0416041439b5abb7415fb8629b55c137d12a01c35fb49486";
    
    bytes constant SECP384R1_SIGNATURE = hex"3044b552135e5eb46368e739b3138f9f1f2eb37a0518f564d2767d02ac67a9f41fb71bad06a99f54ee2e43ead2916f630e07a31eb5214798e5ecb032e49585f5d3d52b6f74d8bd71fbfd606a4466ae7a33723520475d1367c1a35e30a0e80a96";
    
    bytes constant SECP384R1_PUBKEY = hex"56931fd7d42942eec92298d7291371cdbac29c60230c9f635d010939ab7f8f5d977ccfe90bd7528cafa53afad6225bf61e2af4d20831aed1e6b578ccb00e1534182f6d1ee6bf524fbd62bd056d0d538c24eb7f2a436e336e139f00a072b0ba1a";

    // Test data for BrainpoolP384r1
    bytes constant BRAINPOOL_MESSAGE = hex"30820388a00302010202013d300a06082a8648ce3d0403023057310b3009060355040613024c5631243022060355040a0c1b4e6174696f6e616c20536563757269747920417574686f726974793114301206035504030c0b43534341204c6174766961310c300a06035504051303303038301e170d3230313030323039353130385a170d3331303130323130353130385a3059310b3009060355040613024c5631343032060355040a0c2b4f6666696365206f6620436974697a656e7368697020616e64204d6967726174696f6e20416666616972733114301206035504030c0b4453204c61747669612031308201333081ec06072a8648ce3d02013081e0020101302c06072a8648ce3d0101022100a9fb57dba1eea9bc3e660a909d838d726e3bf623d52620282013481d1f6e5377304404207d5a0975fc2c3057eef67530417affe7fb8055c126dc5c6ce94a4b44f330b5d9042026dc5c6ce94a4b44f330b5d9bbd77cbf958416295cf7e1ce6bccdc18ff8c07b60441048bd2aeb9cb7e57cb2c4b482ffc81b7afb9de27e1e3bd23c23a4453bd9ace3262547ef835c3dac4fd97f8461a14611dc9c27745132ded8e545c1d54c72f046997022100a9fb57dba1eea9bc3e660a909d838d718c397aa3b561a6f7901e0e82974856a702010103420004039499e285521446ae25b2a4bbd0b24bfbf0b2887cdc813b4b3e2e0537f91877741deacf543de2afa050d552ab8dc5c140043514b6bf4da3a3598c56282a6213a382016530820161301d0603551d0e04160414120ef5c34d19b3b3e25f61462a61ec1e8f1f6add302d0603551d1104263024a410300e310c300a06035504070c034c564181106e706b6440706d6c702e676f762e6c76300e0603551d0f0101ff040403020780301f0603551d23041830168014b72748d1e35062f7f6bd5b2df43eb8ccb8601ea03015060767810801010602040a30080201003103130150306d0603551d1f046630643030a02ea02c862a68747470733a2f2f706b64646f776e6c6f6164312e6963616f2e696e742f43524c732f4c56412e63726c3030a02ea02c862a68747470733a2f2f706b64646f776e6c6f6164322e6963616f2e696e742f43524c732f4c56412e63726c302d0603551d1204263024a410300e310c300a06035504070c034c564181106e706b6440706d6c702e676f762e6c76302b0603551d1004243022800f32303230313030323039353130385a810f32303231303130323130353130385a";
    
    bytes constant BRAINPOOL_SIGNATURE = hex"42d803dcea3f9809cda4ce5a541d969dbeacd6ab7bef7788db1e4a00dac3ae87c1c241c24bb39e041725e607718fc322306b08967b56e4e49d7c9afc48833f580ac9b49cdcec0962d564f89a8f0b57a9742573ebcbe709869253e8b466cb33be";
    
    bytes constant BRAINPOOL_PUBKEY = hex"65f48a6a05d2a1a7f038a0dc909d572023e42e119638e48097436185f6f46b4007ca81ce970d679e41574ad47223e7820d560be7bbda5a7081f729c0f530ec4053f849add568bbf30047515327d264abaf867b35c87d24a1f8ed3dc039138c0a";

    function setUp() public {
        ecdsa384Mock = new ECDSA384Mock();
    }

    // ============ Gas Benchmarking Tests ============
    // These tests will be tracked by Foundry's built-in gas reporting

    function testGas_SECP384r1_ValidSignature() public {
        bool result = ecdsa384Mock.verifySECP384r1(SECP384R1_MESSAGE, SECP384R1_SIGNATURE, SECP384R1_PUBKEY);
        assertTrue(result);
    }

    function testGas_SECP384r1_InvalidSignature() public {
        bytes memory invalidMessage = hex"0123456789";
        bool result = ecdsa384Mock.verifySECP384r1(invalidMessage, SECP384R1_SIGNATURE, SECP384R1_PUBKEY);
        assertFalse(result);
    }

    function testGas_BrainpoolP384r1_ValidSignature() public {
        bool result = ecdsa384Mock.verifyBrainpoolP384r1(BRAINPOOL_MESSAGE, BRAINPOOL_SIGNATURE, BRAINPOOL_PUBKEY);
        assertTrue(result);
    }

    function testGas_WithoutHashing() public {
        bytes memory hashedMessage = hex"fc000000009322da48a8586f26f148003932f6d4c0d1ce3a21798f7b651dab7642188c9061a66dc9b190e00b0290e264";
        bytes memory signature = hex"e14f41a5fc83aa4725a9ea60ab5b0b9de27f519af4b557a601f1fee0243f8eee5180f8c531414f3473f4457430cb7a261047ed2bf1f98e3ce93e8fdbdc63cc79f238998fee74e1bb6cd708694950bbffe3945066064da043f04d7083d0a596ec";
        bytes memory pubKey = hex"2da57dda1089276a543f9ffdac0bff0d976cad71eb7280e7d9bfd9fee4bdb2f20f47ff888274389772d98cc5752138aa4b6d054d69dcf3e25ec49df870715e34883b1836197d76f8ad962e78f6571bbc7407b0d6091f9e4d88f014274406174f";
        
        bool result = ecdsa384Mock.verifySECP384r1WithoutHashing(hashedMessage, signature, pubKey);
        assertTrue(result);
    }

    // ============ Edge Case Gas Tests ============

    function testGas_ZeroR() public {
        bytes memory sigWithZeroR = _modifyLeft(SECP384R1_SIGNATURE, hex"00");
        bool result = ecdsa384Mock.verifySECP384r1(SECP384R1_MESSAGE, sigWithZeroR, SECP384R1_PUBKEY);
        assertFalse(result);
    }

    function testGas_ZeroS() public {
        bytes memory sigWithZeroS = _modifyRight(SECP384R1_SIGNATURE, hex"00");
        bool result = ecdsa384Mock.verifySECP384r1(SECP384R1_MESSAGE, sigWithZeroS, SECP384R1_PUBKEY);
        assertFalse(result);
    }

    function testGas_InvalidCurvePoint() public {
        bytes memory invalidPubKey = _modifyLeft(SECP384R1_PUBKEY, hex"00");
        bool result = ecdsa384Mock.verifySECP384r1(SECP384R1_MESSAGE, SECP384R1_SIGNATURE, invalidPubKey);
        assertFalse(result);
    }

    // ============ Comprehensive Functional Tests ============

    function test_SECP384r1_ValidSignature() public {
        assertTrue(ecdsa384Mock.verifySECP384r1(SECP384R1_MESSAGE, SECP384R1_SIGNATURE, SECP384R1_PUBKEY));
    }

    function test_SECP384r1_InvalidMessage() public {
        bytes memory invalidMessage = hex"0123456789";
        assertFalse(ecdsa384Mock.verifySECP384r1(invalidMessage, SECP384R1_SIGNATURE, SECP384R1_PUBKEY));
    }

    function test_BrainpoolP384r1_ValidSignature() public {
        assertTrue(ecdsa384Mock.verifyBrainpoolP384r1(BRAINPOOL_MESSAGE, BRAINPOOL_SIGNATURE, BRAINPOOL_PUBKEY));
    }

    function test_ZeroRSignature() public {
        bytes memory sigWithZeroR = _modifyLeft(SECP384R1_SIGNATURE, hex"00");
        assertFalse(ecdsa384Mock.verifySECP384r1(SECP384R1_MESSAGE, sigWithZeroR, SECP384R1_PUBKEY));
    }

    function test_ZeroSSignature() public {
        bytes memory sigWithZeroS = _modifyRight(SECP384R1_SIGNATURE, hex"00");
        assertFalse(ecdsa384Mock.verifySECP384r1(SECP384R1_MESSAGE, sigWithZeroS, SECP384R1_PUBKEY));
    }

    function test_RGreaterThanN() public {
        bytes memory n = hex"ffffffffffffffffffffffffffffffffffffffffffffffffc7634d81f4372ddf581a0db248b0a77aecec196accc52973";
        bytes memory modifiedSig = _modifyLeft(SECP384R1_SIGNATURE, n);
        assertFalse(ecdsa384Mock.verifySECP384r1(SECP384R1_MESSAGE, modifiedSig, SECP384R1_PUBKEY));
    }

    function test_SGreaterThanLowSmax() public {
        bytes memory lowSmaxPlusOne = hex"7fffffffffffffffffffffffffffffffffffffffffffffffe3b1a6c0fa1b96efac0d06d9245853bd76760cb5666294ba";
        bytes memory modifiedSig = _modifyRight(SECP384R1_SIGNATURE, lowSmaxPlusOne);
        assertFalse(ecdsa384Mock.verifySECP384r1(SECP384R1_MESSAGE, modifiedSig, SECP384R1_PUBKEY));
    }

    function test_InvalidSignatureLength() public {
        bytes memory wrongSig = hex"3066023100a2fcd465ab5b507fc55941c1c6cd8286de04b83c94c6be25b5bdf58e27d86c3759d5f94ffcbd009618b6371bc51994f0023100d708d5045caa4a61cad42622c14bfb3343a5a9dc8fdbd19ce46b9e24c2aff84ba5114bb543fc4b0099f369079302b721";
        
        vm.expectRevert();
        ecdsa384Mock.verifySECP384r1(SECP384R1_MESSAGE, wrongSig, SECP384R1_PUBKEY);
    }

    function test_InvalidPubKeyLength() public {
        bytes memory wrongPubKey = hex"3076301006072a8648ce3d020106052b81040022036200041d77728fada41a8a7a23fe922e4e2dc8881a94b72a0612077ad80eeef13ff3bbea92aeef36a0f65885417aea104b86b76aedc226e260f7d0eeea8405b9269f354d929e5a98cab64fe192db94ed9335b7395e38e99b8bfaf32effa163a92889f9";
        
        vm.expectRevert();
        ecdsa384Mock.verifySECP384r1(SECP384R1_MESSAGE, SECP384R1_SIGNATURE, wrongPubKey);
    }

    function test_ZeroCurveParameters() public {
        bytes memory zeroParameter = hex"000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000";
        assertFalse(ecdsa384Mock.verifySECP384r1CustomCurveParameters(
            SECP384R1_MESSAGE, 
            SECP384R1_SIGNATURE, 
            SECP384R1_PUBKEY, 
            zeroParameter, 
            zeroParameter
        ));
    }

    function test_InvalidCurvePoints() public {
        bytes memory p = hex"fffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffeffffffff0000000000000000ffffffff";
        
        // Test x = 0
        bytes memory pubKeyZeroX = _modifyLeft(SECP384R1_PUBKEY, hex"00");
        assertFalse(ecdsa384Mock.verifySECP384r1(SECP384R1_MESSAGE, SECP384R1_SIGNATURE, pubKeyZeroX));
        
        // Test y = 0
        bytes memory pubKeyZeroY = _modifyRight(SECP384R1_PUBKEY, hex"00");
        assertFalse(ecdsa384Mock.verifySECP384r1(SECP384R1_MESSAGE, SECP384R1_SIGNATURE, pubKeyZeroY));
        
        // Test x = p
        bytes memory pubKeyXEqualsP = _modifyLeft(SECP384R1_PUBKEY, p);
        assertFalse(ecdsa384Mock.verifySECP384r1(SECP384R1_MESSAGE, SECP384R1_SIGNATURE, pubKeyXEqualsP));
        
        // Test y = p
        bytes memory pubKeyYEqualsP = _modifyRight(SECP384R1_PUBKEY, p);
        assertFalse(ecdsa384Mock.verifySECP384r1(SECP384R1_MESSAGE, SECP384R1_SIGNATURE, pubKeyYEqualsP));
    }

    // ============ Fuzz Testing for Gas Analysis ============

    function testFuzz_MessageVariations(bytes calldata randomMessage) public {
        vm.assume(randomMessage.length > 0 && randomMessage.length <= 1000);
        
        bool result = ecdsa384Mock.verifySECP384r1(randomMessage, SECP384R1_SIGNATURE, SECP384R1_PUBKEY);
        
        // Most random messages should fail verification
        if (keccak256(randomMessage) != keccak256(SECP384R1_MESSAGE)) {
            assertFalse(result);
        }
    }

    // ============ Helper Functions ============

    function _modifyLeft(bytes memory value, bytes memory newData) internal pure returns (bytes memory) {
        bytes memory newValue = new bytes(96);
        
        // Copy newData to the left part (first 48 bytes)
        uint256 newDataLen = newData.length > 48 ? 48 : newData.length;
        for (uint256 i = 0; i < newDataLen; i++) {
            newValue[i] = newData[i];
        }
        
        // Copy right part from original (last 48 bytes)
        for (uint256 i = 0; i < 48; i++) {
            newValue[48 + i] = value[48 + i];
        }
        
        return newValue;
    }

    function _modifyRight(bytes memory value, bytes memory newData) internal pure returns (bytes memory) {
        bytes memory newValue = new bytes(96);
        
        // Copy left part from original (first 48 bytes)
        for (uint256 i = 0; i < 48; i++) {
            newValue[i] = value[i];
        }
        
        // Copy newData to the right part (last 48 bytes)
        uint256 newDataLen = newData.length > 48 ? 48 : newData.length;
        for (uint256 i = 0; i < newDataLen; i++) {
            newValue[48 + i] = newData[i];
        }
        
        return newValue;
    }
}