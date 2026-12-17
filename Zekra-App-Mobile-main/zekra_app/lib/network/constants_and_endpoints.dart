/// @author Abdelaziz Salah
/// @date 3/11/2022
/// this is a file contaning the constant baseURL and the endpoints of the API
library;

// if we used this it will cause error, because the local host is not defined in the
// DNS, so it is only defined for the local PC, so instead we used a local IP
// address which allows us to connect the emulator to the local host.
// const baseUrl = 'http://localhost:3000'; -> use this in postman for testing.
// const baseUrl =
//     'http://localhost:3000'; // -> use this in the emulator for testing.
//! use the above for the desktop application, and the below for the mobile application.
// const baseUrl =
//     'http://10.0.2.2:3000'; // -> use this in the emulator for testing.
// var token =
//     'eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJ1c2VyX2lkIjoiMTMxOSIsImZpcnN0X25hbWUiOiJSZWRhIiwibGFzdF9uYW1lIjoiU2F5ZWQiLCJlbWFpbCI6IlJlZGFTYXllZEBnbWFpbC5jb20iLCJyb2xlIjoidXNlciIsInZhbGlkaXR5IjoxfQ.bO-cWNicRS6sswmwvn_NAUUHFqPSJe07uqF71vXy2A8';
var accessToken = 'noToken';
//? testing URL
const baseUrl = 'http://10.0.2.2:3000/api'; // testing account

//? user data
const noToken = 'noToken';
const noRole = 'noRole';

/// User Authentication Endpoints
const signUpEndPoint = '/user-auth/signup';
const logOutEndPoint = '/user-auth/logout';
const signInEndPoint = '/auth/login'; // common for both admins and users